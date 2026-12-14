
#!/usr/bin/env python3

import subprocess
import sys

# AWS Configuration
AWS_REGION = "us-east-1"
AWS_ACCOUNT_ID = "122610519603"
AWS_PROFILE = "demo-microservice"

# Source Image Configuration
SOURCE_REGISTRY = "docker.io/istio"
VERSION = "1.20.3"
PLATFORM = "linux/amd64"

# ECR Configuration
ECR_REGISTRY = (
    f"{AWS_ACCOUNT_ID}.dkr.ecr."
    f"{AWS_REGION}.amazonaws.com"
)

ECR_PREFIX = "ecommerce-dev"


def run_command(command):

    subprocess.run(command, check=True)


def check_requirements():

    print("\nChecking system requirements")

    run_command(["docker", "--version"])
    run_command(["aws", "--version"])
    run_command(["docker", "info", "--format", "{{.ServerVersion}}"])


def pull_image(source_image):

    upstream = (
        f"{SOURCE_REGISTRY}/examples-"
        f"{source_image}:{VERSION}"
    )

    local_image = f"{source_image}:{VERSION}"

    print(f"\nPulling: {upstream}")

    run_command([
        "docker", "pull",
        "--platform", PLATFORM,
        upstream
    ])

    print(f"Renaming local image: {local_image}")

    run_command([
        "docker", "tag",
        upstream,
        local_image
    ])

    print(f"Local image ready: {local_image}")


def verify_local_images(images):

    print("\nVerifying local images")

    for source_image in images:

        local_image = f"{source_image}:{VERSION}"

        run_command([
            "docker", "image", "inspect",
            local_image,
            "--format",
            "{{.RepoTags}} {{.Os}}/{{.Architecture}}"
        ])


def check_account():

    print("\nVerifying AWS account")

    result = subprocess.run(
        [
            "aws", "sts", "get-caller-identity",
            "--profile", AWS_PROFILE,
            "--region", AWS_REGION,
            "--query", "Account",
            "--output", "text"
        ],
        capture_output=True,
        text=True,
        check=True
    )

    current_account = result.stdout.strip()

    if current_account != AWS_ACCOUNT_ID:

        raise RuntimeError(
            f"Incorrect AWS account: {current_account}"
        )

    print(f"Verified AWS Account: {current_account}")


def login_ecr():

    print("\nAuthenticating to Amazon ECR")

    result = subprocess.run(
        [
            "aws", "ecr", "get-login-password",
            "--profile", AWS_PROFILE,
            "--region", AWS_REGION
        ],
        capture_output=True,
        text=True,
        check=True
    )

    subprocess.run(
        [
            "docker", "login",
            "--username", "AWS",
            "--password-stdin", ECR_REGISTRY
        ],
        input=result.stdout,
        text=True,
        check=True
    )


def push_image(source_image, repository):

    source = f"{source_image}:{VERSION}"

    destination = (
        f"{ECR_REGISTRY}/{ECR_PREFIX}/"
        f"{repository}:{VERSION}"
    )

    print(f"\nTagging: {destination}")

    run_command([
        "docker", "tag",
        source,
        destination
    ])

    print(f"Pushing: {destination}")

    run_command([
        "docker", "push",
        destination
    ])

    print(f"SUCCESS: {repository}")


def verify_ecr_image(repository):

    print(f"\nVerifying: {ECR_PREFIX}/{repository}")

    run_command([
        "aws", "ecr", "describe-images",
        "--profile", AWS_PROFILE,
        "--region", AWS_REGION,
        "--repository-name",
        f"{ECR_PREFIX}/{repository}",
        "--image-ids",
        f"imageTag={VERSION}",
        "--query",
        "imageDetails[].{Tag:imageTags,Digest:imageDigest}",
        "--output", "table"
    ])


def main():

    images = {
        "bookinfo-productpage-v1": "productpage",
        "bookinfo-details-v1": "details",
        "bookinfo-reviews-v1": "reviews-v1",
        "bookinfo-ratings-v1": "ratings"
    }

    try:

        check_requirements()

        # Phase 1: Pull and rename local images
        print("\n===== PHASE 1: IMAGE PULL =====")

        for source_image in images:

            pull_image(source_image)

        # Phase 2: Verify local images
        print("\n===== PHASE 2: LOCAL VERIFICATION =====")

        verify_local_images(images)

        # Phase 3: AWS Authentication
        print("\n===== PHASE 3: AWS AUTHENTICATION =====")

        check_account()
        login_ecr()

        # Phase 4: Push images to ECR
        print("\n===== PHASE 4: IMAGE PUSH =====")

        for source_image, repository in images.items():

            push_image(source_image, repository)

        # Phase 5: Verify ECR images
        print("\n===== PHASE 5: ECR VERIFICATION =====")

        for repository in images.values():

            verify_ecr_image(repository)

        print("\n" + "=" * 60)
        print("IMAGE MIRRORING COMPLETED SUCCESSFULLY")
        print("=" * 60)

    except subprocess.CalledProcessError as error:

        print(f"\nCommand failed: {error}", file=sys.stderr)

        if error.stderr:
            print(error.stderr, file=sys.stderr)

        sys.exit(1)

    except (RuntimeError, OSError) as error:

        print(f"\nERROR: {error}", file=sys.stderr)

        sys.exit(1)


if __name__ == "__main__":
    main()
