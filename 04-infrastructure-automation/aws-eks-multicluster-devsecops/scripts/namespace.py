#!/usr/bin/env python3
"""Generate one Kubernetes Namespace manifest per microservice."""

from pathlib import Path

# Each microservice gets a namespace with the same name.
namespaces = ["productpage", "details", "reviews", "ratings"]

# Resolve paths from this script's location so it works from any working directory.
PROJECT_ROOT = Path(__file__).resolve().parent.parent
K8S_DIR = PROJECT_ROOT / "k8s"

# Save each manifest inside its existing microservice folder, for example:
# k8s/productpage/namespace.yaml
for namespace in namespaces:
    directory = K8S_DIR / namespace
    file_path = directory / "namespace.yaml"

    # Disable automatic Istio sidecar injection when the namespace is created.
    content = f"""apiVersion: v1
kind: Namespace
metadata:
  name: {namespace}
  labels:
    istio-injection: disabled
"""

    # Write the manifest and print its path relative to the project root.
    file_path.write_text(content, encoding="utf-8")
    print(f"Created: {file_path.relative_to(PROJECT_ROOT)}")

print("\nAll namespace manifests generated successfully.")
