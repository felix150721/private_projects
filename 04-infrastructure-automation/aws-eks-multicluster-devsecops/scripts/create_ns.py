#!/usr/bin/env python3
"""Creating namespaces"""

from pathlib import Path
import subprocess

# Each microservice gets a namespace with the same name.
namespaces = ["productpage", "details", "reviews", "ratings"]

# Resolve paths from this script's location so it works from any working directory.
ROOT_PATH = Path(__file__).resolve().parent.parent
K8S_DIR = ROOT_PATH / "k8s"

# Save each manifest inside its existing microservice folder, for example:
# k8s/productpage/namespace.yaml
for namespace in namespaces:
    directory = K8S_DIR / namespace
    file_path = directory / "namespace.yaml"
    subprocess.run(
        ["kubectl", "apply", "-f", str(file_path)],
        check=True,
    )
