
#!/usr/bin/env python3

import os
import sys
import json
import subprocess
import tempfile

from pathlib import Path
from urllib.request import Request, urlopen


# ==================================================
# PROJECT CONFIGURATION
# ==================================================

EXPECTED_BRANCH = "main"

EXPECTED_WORKFLOW = ".github/workflows/terraform-eks-multicluster.yml"

STATE_KEY = "dev/cluster-01.tfstate"

PLAN_PREFIX = "plans/dev/cluster-01"


# ==================================================
# FUNCTION 1: Validate Plan Run ID and Attempt
# ==================================================

def validate_input():

    # Read environment variables from GitHub Actions
    run_id = os.environ["PLAN_RUN_ID"]
    attempt = os.environ["PLAN_RUN_ATTEMPT"]

    # Both values must be positive ASCII numbers
    for value in [run_id, attempt]:

        if not value.isascii() or not value.isdigit():
            sys.exit("ERROR: Invalid Run ID or Attempt")

        if value.startswith("0"):
            sys.exit("ERROR: Run ID and Attempt must be positive")

    print("SUCCESS: Input validation passed")

    return run_id, attempt


# ==================================================
# FUNCTION 2: Verify Terraform Plan Workflow
# ==================================================

def verify_plan():

    run_id, attempt = validate_input()

    # STEP 1: Read GitHub environment variables

    token = os.environ["GITHUB_TOKEN"]
    repository = os.environ["GITHUB_REPOSITORY"]
    api_url = os.environ["GITHUB_API_URL"]


    # STEP 2: Build GitHub API URL

    url = (
        f"{api_url}/repos/{repository}"
        f"/actions/runs/{run_id}/attempts/{attempt}"
    )

    print(f"Request URL: {url}")


    # STEP 3: Prepare HTTP request

    request = Request(
        url,
        headers={
            "Authorization": f"Bearer {token}",
            "Accept": "application/vnd.github+json",
            "X-GitHub-Api-Version": "2022-11-28"
        },
        method="GET"
    )


    # STEP 4: Send request and read JSON response

    with urlopen(request, timeout=30) as response:

        run = json.load(response)


    # STEP 5: Verify workflow information

    if run["status"] != "completed":
        sys.exit("ERROR: Plan is not completed")

    if run["conclusion"] != "success":
        sys.exit("ERROR: Plan was not successful")

    if run["head_branch"] != EXPECTED_BRANCH:
        sys.exit("ERROR: Incorrect branch")

    if run["path"].split("@")[0] != EXPECTED_WORKFLOW:
        sys.exit("ERROR: Incorrect workflow")


    # STEP 6: Get and validate original Git commit

    commit_sha = run["head_sha"]

    if len(commit_sha) != 40:
        sys.exit("ERROR: Invalid Commit SHA")

    for character in commit_sha:

        if character not in "0123456789abcdef":
            sys.exit("ERROR: Invalid Commit SHA")


    # STEP 7: Pass Commit SHA to GitHub Actions

    with open(os.environ["GITHUB_OUTPUT"], "a") as file:

        file.write(f"commit_sha={commit_sha}\n")

    print(f"Commit SHA: {commit_sha}")
    print("SUCCESS: Terraform Plan verified")


# ==================================================
# FUNCTION 3: Terraform Apply
# ==================================================

def apply_plan():

    run_id, attempt = validate_input()


    # STEP 1: Read environment variables

    bucket = os.environ["TF_STATE_BUCKET"]
    account_id = os.environ["TF_VAR_aws_account_id"]
    tf_root = Path(os.environ["TF_ROOT"])


    # STEP 2: Verify AWS identity

    result = subprocess.run(
        ["aws", "sts", "get-caller-identity", "--output", "json"],
        capture_output=True,
        text=True,
        check=True
    )

    identity = json.loads(result.stdout)

    if identity["Account"] != account_id:
        sys.exit("ERROR: Incorrect AWS account")

    print(f"AWS Account: {identity['Account']}")
    print(f"Identity ARN: {identity['Arn']}")


    # STEP 3: Verify S3 bucket access

    s3_check = [
        "aws", "s3api", "head-bucket",
        "--bucket", bucket,
        "--expected-bucket-owner", account_id
    ]

    subprocess.run(s3_check, check=True)

    print("SUCCESS: S3 bucket accessible")


    # STEP 4: Check required Terraform files

    lock_file = tf_root / ".terraform.lock.hcl"

    if not lock_file.is_file():
        sys.exit("ERROR: Terraform lock file missing")

    if (tf_root / "errored.tfstate").exists():
        sys.exit("ERROR: Unrecovered Terraform state exists")


    # STEP 5: Initialize Terraform

    subprocess.run(
        [
            "terraform", "init",
            "-input=false",
            "-reconfigure",
            "-lockfile=readonly"
        ],
        cwd=tf_root,
        check=True
    )

    print("SUCCESS: Terraform initialized")


    # STEP 6: Define the original Plan location in S3

    s3_path = (
        f"s3://{bucket}/{PLAN_PREFIX}/"
        f"{run_id}/{attempt}/tfplan"
    )


    # STEP 7: Create temporary directory

    with tempfile.TemporaryDirectory(
        dir=os.environ["RUNNER_TEMP"]
    ) as temp_dir:

        plan_file = Path(temp_dir) / "tfplan"


        # STEP 8: Download the original Plan

        subprocess.run(
            ["aws", "s3", "cp", s3_path, str(plan_file)],
            check=True
        )

        if not plan_file.is_file():
            sys.exit("ERROR: Plan file not found")

        if plan_file.stat().st_size == 0:
            sys.exit("ERROR: Plan file is empty")

        print("SUCCESS: Plan file downloaded")


        # STEP 9: Check S3 again before Apply

        subprocess.run(s3_check, check=True)


        # STEP 10: Apply the saved Terraform Plan

        subprocess.run(
            [
                "terraform", "apply",
                "-input=false",
                "-lock-timeout=5m",
                str(plan_file)
            ],
            cwd=tf_root,
            check=True
        )

        print("SUCCESS: Terraform Apply completed")


        # STEP 11: Verify Terraform state in S3

        subprocess.run(
            [
                "aws", "s3api", "head-object",
                "--bucket", bucket,
                "--key", STATE_KEY,
                "--expected-bucket-owner", account_id
            ],
            check=True
        )

        print("SUCCESS: Remote state verified")


    # Temporary directory is automatically removed here

    print("SUCCESS: All deployment steps completed")


# ==================================================
# MAIN PROGRAM
# ==================================================

if __name__ == "__main__":

    # Check whether a command-line argument is provided
    if len(sys.argv) != 2:
        sys.exit("Usage: terraform_apply.py verify-plan or apply")

    stage = sys.argv[1]

    if stage == "verify-plan":

        verify_plan()

    elif stage == "apply":

        apply_plan()

    else:

        sys.exit("ERROR: Invalid stage")
