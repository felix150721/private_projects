
#!/usr/bin/env python3

import os
import sys
import subprocess


# ==========================================
# Configuration
# ==========================================

AWS_REGION = os.environ["AWS_REGION"]
AWS_ACCOUNT_ID = os.environ["AWS_ACCOUNT_ID"]

ECR_REGISTRY = f"{AWS_ACCOUNT_ID}.dkr.ecr.{AWS_REGION}.amazonaws.com"

ECR_PREFIX = "microservices-dev"

SOURCE_REGISTRY = "docker.io/istio"

VERSION = "1.20.3"


# Define source images and destination repositories

images = {
    "bookinfo-productpage-v1": "productpage",
    "bookinfo-details-v1": "details",
    "bookinfo-reviews-v1": "reviews-v1",
    "bookinfo-ratings-v1": "ratings"
}


# ==========================================
# Step 1: Verify AWS Account
# ==========================================

result = subprocess.run(
    [
        "aws", "sts", "get-caller-identity",
        "--query", "Account",
        "--output", "text"
    ],
    capture_output=True,
    text=True,
    check=True
)

current_account = result.stdout.strip()

if current_account != AWS_ACCOUNT_ID:

    sys.exit("ERROR: Incorrect AWS account")

print(f"SUCCESS: AWS Account verified: {current_account}")


# ==========================================
# Step 2: Get ECR Login Password
# ==========================================

result = subprocess.run(
    [
        "aws", "ecr", "get-login-password",
        "--region", AWS_REGION
    ],
    capture_output=True,
    text=True,
    check=True
)

# aws ecr get-login-password --region us-east-1 --profile your-profile

password = result.stdout.strip()


# ==========================================
# Step 3: Login to ECR
# ==========================================

subprocess.run(
    [
        "docker", "login",
        "--username", "AWS",
        "--password-stdin", ECR_REGISTRY
    ],
    input=password,
    text=True,
    check=True
)

print("SUCCESS: ECR login completed")


# ==========================================
# Step 4: Pull, Tag and Push Images
# ==========================================
# Perform operation

try:

    for image, repository in images.items():

        # Original public image
        source = f"{SOURCE_REGISTRY}/examples-{image}:{VERSION}"

        # Destination ECR image
        destination = f"{ECR_REGISTRY}/{ECR_PREFIX}/{repository}:{VERSION}"

        print(f"\nProcessing: {repository}")


        # Pull image from Docker Hub
        subprocess.run(
            ["docker", "pull", "--platform", "linux/amd64", source],
            check=True
        )


        # Tag image for ECR
        subprocess.run(
            ["docker", "tag", source, destination],
            check=True
        )


        # Push image to ECR
        subprocess.run(
            ["docker", "push", destination],
            check=True
        )

        print(f"SUCCESS: {destination}")


# ==========================================
# Step 5: Logout from ECR
# ==========================================
# clean up operation

finally:

    subprocess.run(
        ["docker", "logout", ECR_REGISTRY],
        check=False
    )


print("\nSUCCESS: All Bookinfo images pushed")
