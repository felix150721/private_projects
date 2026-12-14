#!/usr/bin/env python3

from pathlib import Path

# Define the project root directory
PROJECT_ROOT = Path(__file__).resolve().parent.parent

# Define the Terraform bootstrap directory
BOOTSTRAP_DIR = PROJECT_ROOT / "terraform" / "bootstrap"

# Create the bootstrap directory if it does not exist
BOOTSTRAP_DIR.mkdir(parents=True, exist_ok=True)

# Define required Terraform configuration files
files = [
    "versions.tf",
    "providers.tf",
    "variables.tf",
    "terraform.tfvars",
    "data.tf",
    "s3-backend.tf",
    "github-oidc.tf",
    "terraform-role.tf",
    "terraform-policy.tf",
    "ecr-push-role.tf",
    "ecr-push-policy.tf",
    "eks-deploy-role.tf",
    "eks-deploy-policy.tf",
    "outputs.tf"
]

# Create each Terraform file without overwriting existing content
for filename in files:

    file_path = BOOTSTRAP_DIR / filename

    if file_path.exists():
        print(f"Skipped: {filename}")
        continue

    file_path.touch() # creates an empty file at that path if it doesn’t exist.

    print(f"Created: {file_path.relative_to(PROJECT_ROOT)}")

print("\nBootstrap directory preparation completed.")