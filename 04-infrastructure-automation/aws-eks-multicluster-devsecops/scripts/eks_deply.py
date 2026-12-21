
#!/usr/bin/env python3

import sys
import subprocess

from pathlib import Path


# ==========================================
# Configuration
# ==========================================

# Kubernetes context alias
CONTEXT = "microservices-eks"

# Find the project root directory
PROJECT_ROOT = Path(__file__).resolve().parent.parent

# Kubernetes manifests directory
K8S_DIR = PROJECT_ROOT / "k8s"


# Microservice namespace and deployment filename
services = {
    "details": "deployment.yaml",
    "reviews": "deployment-v1.yaml",
    "productpage": "deployment.yaml"
}


# ==========================================
# Step 1: Verify required manifest files
# ==========================================

for namespace, deployment in services.items(): # .items() က dictionary ထဲက key နဲ့ value နှစ်ခုလုံးကို ထုတ်ယူပေးပါတယ်။

    files = [
        "serviceaccount.yaml",
        "service.yaml",
        deployment
    ]

    for filename in files:

        file_path = K8S_DIR / namespace / filename

        if not file_path.is_file():

            sys.exit(f"ERROR: File not found: {file_path}")

        print(f"FOUND: {file_path.name}")


print("SUCCESS: All required manifests found")


# ==========================================
# Step 2: Verify deployment access
# ==========================================

for namespace in services:

    service_account = K8S_DIR / namespace / "serviceaccount.yaml"

    # Test API access and namespace availability
    # without creating the resource
    subprocess.run(
        [
            "kubectl", "--context", CONTEXT,
            "-n", namespace,
            "apply",
            "--dry-run=server",
            "-f", str(service_account)
        ],
        check=True
    )

    print(f"SUCCESS: Access verified for {namespace}")


# ==========================================
# Step 3: Deploy microservices
# ==========================================

for namespace, deployment in services.items():

    print(f"\nDeploying: {namespace}")

    files = [
        "serviceaccount.yaml",
        "service.yaml",
        deployment
    ]

    for filename in files:

        file_path = K8S_DIR / namespace / filename

        subprocess.run(
            [
                "kubectl", "--context", CONTEXT,
                "-n", namespace,
                "apply",
                "-f", str(file_path)
            ],
            check=True
        )

    print(f"SUCCESS: Manifests applied for {namespace}")


# ==========================================
# Step 4: Verify deployment rollout
# ==========================================

for namespace, deployment in services.items():

    deployment_file = K8S_DIR / namespace / deployment

    print(f"\nChecking rollout: {namespace}")

    subprocess.run(
        [
            "kubectl", "--context", CONTEXT,
            "-n", namespace,
            "rollout", "status",
            "-f", str(deployment_file),
            "--timeout=300s"
        ],
        check=True
    )

    print(f"SUCCESS: {namespace} rollout completed")


# ==========================================
# Step 5: Display deployed resources
# ==========================================

for namespace in services:

    print(f"\n========== {namespace} ==========")

    subprocess.run(
        [
            "kubectl", "--context", CONTEXT,
            "-n", namespace,
            "get", "deployments,pods,services"
        ],
        check=True
    )


print("\nSUCCESS: All microservices deployed")
