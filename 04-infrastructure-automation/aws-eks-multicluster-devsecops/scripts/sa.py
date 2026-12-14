#!/usr/bin/env python3

from pathlib import Path

microservices = ["productpage", "details", "reviews", "ratings"]

PROJECT_ROOT = Path(__file__).resolve().parent.parent
K8S_DIR = PROJECT_ROOT / "k8s"

for microservice in microservices:
    directory = K8S_DIR / microservice
    file_path = directory / "serviceaccount.yaml"
    service_account = f"{microservice}-sa"

    content = f"""apiVersion: v1
kind: ServiceAccount
metadata:
  name: {service_account}
  namespace: {microservice}
  labels:
    app: {microservice}
"""

    file_path.write_text(content, encoding="utf-8")
    print(f"Created: {file_path.relative_to(PROJECT_ROOT)}")

print("\nAll ServiceAccount manifests generated successfully.")
