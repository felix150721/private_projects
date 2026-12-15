# Find unner EC2
aws ec2 describe-instances \
    --filters \
    "Name=tag:Name,Values=ecommerce-gitlab-runner-dev" \
    "Name=instance-state-name,Values=running" \
    --query 'Reservations[].Instances[].{InstanceId:InstanceId,PrivateIP:PrivateIpAddress,State:State.Name}' \
    --region us-east-1 \
    --profile demo-microservice \
    --output table

# Connect using AWS Session Manager
aws ssm start-session \
    --target  i-032e2f541a2d941a1 \
    --region us-east-1 \
    --profile demo-microservice

# Verify existing Runner environment
whoami
hostname
uname -m
cat /etc/os-release
sudo systemctl status gitlab-runner --no-pager
docker --version
sudo systemctl status docker --no-pager

# Github connectivity
curl -I https://github.com
curl -I https://api.github.com


----------------------------------------------------------------

1- Connect to ec2 runner
sudo -iu github-runner

2- Verify current user
whoami
hostname

3- Check OIDC environment variables
echo "${ACTIONS_ID_TOKEN_REQUEST_URL:-NOT_AVAILABLE}"
if [ -n "$ACTIONS_ID_TOKEN_REQUEST_TOKEN" ]; then
    echo "OIDC request token is available"
else
    echo "OIDC request token is not available"
fi

==> ACTIONS_ID_TOKEN_REQUEST_URL is API URL to provide JWT token by GitHub
==> ACTIONS_ID_TOKEN_REQUEST_TOKEN is  Request Token to Authenticate GitHub OIDC API

--- Creat manual-oidc-test.yml ---
name: Manual OIDC Test

on:
  workflow_dispatch:

permissions:
  id-token: write
  contents: read

jobs:
  manual-oidc:
    if: github.ref == 'refs/heads/main'

    runs-on: [self-hosted, Linux, X64, microservices-dev]

    steps:
      - name: Step 1 - Verify Runner
        run: |
          whoami
          hostname

      - name: Step 2 - Request JWT Token
        shell: bash
        run: |
          set -euo pipefail

          RESPONSE=$(curl -fsS \
            -H "Authorization: Bearer ${ACTIONS_ID_TOKEN_REQUEST_TOKEN}" \
            "${ACTIONS_ID_TOKEN_REQUEST_URL}&audience=sts.amazonaws.com")

          JWT_TOKEN=$(printf '%s' "$RESPONSE" | python3 -c \
            'import sys,json; print(json.load(sys.stdin)["value"])')

          echo "::add-mask::$JWT_TOKEN"

          test -n "$JWT_TOKEN"

          echo "JWT token received successfully"
          echo "JWT token length: ${#JWT_TOKEN}"

          unset RESPONSE JWT_TOKEN
                - name: Step 3 - Decode JWT Token
        shell: bash
        run: |
          set -euo pipefail

          RESPONSE=$(curl -fsS \
            -H "Authorization: Bearer ${ACTIONS_ID_TOKEN_REQUEST_TOKEN}" \
            "${ACTIONS_ID_TOKEN_REQUEST_URL}&audience=sts.amazonaws.com")

          JWT_TOKEN=$(printf '%s' "$RESPONSE" | python3 -c \
            'import sys,json; print(json.load(sys.stdin)["value"])')

          echo "::add-mask::$JWT_TOKEN"

          export JWT_TOKEN

          python3 - <<'PY'
          import os
          import json
          import base64

          token = os.environ["JWT_TOKEN"]

          header, payload, signature = token.split(".")

          def decode(part):
              part += "=" * (-len(part) % 4)
              return json.loads(base64.urlsafe_b64decode(part))

          print("=== JWT HEADER ===")
          print(json.dumps(decode(header), indent=4))

          print("\n=== JWT PAYLOAD ===")
          print(json.dumps(decode(payload), indent=4))

          print("\n=== JWT SIGNATURE ===")
          print("Signature present:", bool(signature))
          print("Signature length:", len(signature))
          PY

          unset RESPONSE JWT_TOKEN

----------------------------------------------------------------------------

git add .github/workflows/manual-oidc-test.yml

git commit -m "Test manual GitHub OIDC token request"

git push origin main