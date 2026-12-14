Phase 1: Project Setup and Configuration

Now we will connect our existing Terraform infrastructure to GitLab CI/CD. 
The goal is to execute Terraform automatically through GitLab without storing permanent AWS access keys.

We will reuse the AWS resources already created using Terraform.

We already have the following:

AWS resource	        Configuration
AWS account	            1234567890123
Terraform state bucket	ecommerce-tfstate-1234567890123-us-east-1
GitLab OIDC provider	https://gitlab.com
IAM role	            gitlab-ecommerce-terraform-dev
State file	            dev/network/terraform.tfstate
Region	                us-east-1

Before running the pipeline, we should make sure the IAM role's trust policy uses the exact GitLab project path, project ID, namespace ID, and protected main branch.

# Configure GitLab CI/CD variables #

Open GitLab project.
>> Navigate to Settings → CI/CD → Variables → Add variable.

Use the following configuration:
- Type: Variable
- Environment scope: All
- Visibility: Masked where supported, or Visible
- Protect variable: Enabled

Key	                                        Value
AWS_ROLE_ARN	                            arn:aws:iam::1234567890123:role/gitlab-ecommerce-terraform-dev
TF_STATE_BUCKET	                            ecommerce-tfstate-1234567890123 -us-east-1

The important thing is IAM trust policy requires ref_protected=true because we will not configure AWS_ACCESS_KEY_ID or AWS_SECRET_ACCESS_KEY in GitLab.

>> Navigate to GitLab → Settings → Repository → Branch rules, and protect main

# Create the GitLab pipeline file #

cd ~/Desktop/hcp-vcs-driven-workflow/aws-eks-ecommerce-devsecops

Create the pipeline file: .gitlab-ci.yml
>> vim .gitlab-ci.yml

"""
stages:
  - validate
  - oidc_test
  - plan
  - apply

variables:
  TF_ROOT: "terraform/environments/dev"
  TF_IN_AUTOMATION: "true"
  TF_INPUT: "false"
  AWS_REGION: "us-east-1"
  AWS_DEFAULT_REGION: "us-east-1"
  AWS_EC2_METADATA_DISABLED: "true"

# Common Terraform job configuration
.terraform_aws:
  image:
    name: hashicorp/terraform:1.14.0
    entrypoint: [""]

  id_tokens:
    GITLAB_OIDC_TOKEN:
      aud: sts.amazonaws.com

  before_script:
    - export AWS_WEB_IDENTITY_TOKEN_FILE="$CI_PROJECT_DIR/.aws-oidc-token"
    - printf '%s' "$GITLAB_OIDC_TOKEN" > "$AWS_WEB_IDENTITY_TOKEN_FILE"
    - cd "$TF_ROOT"
    - terraform init -reconfigure -backend-config="bucket=$TF_STATE_BUCKET"

  after_script:
    - rm -f "$CI_PROJECT_DIR/.aws-oidc-token"

# 1. Validate Terraform configuration
terraform_validate:
  stage: validate

  image:
    name: hashicorp/terraform:1.14.0
    entrypoint: [""]

  script:
    - cd "$TF_ROOT"
    - terraform fmt -check -recursive
    - terraform init -backend=false
    - terraform validate

  rules:
    - if: '$CI_COMMIT_BRANCH == "main"'

# 2. Verify GitLab OIDC authentication
aws_oidc_test:
  stage: oidc_test

  image:
    name: amazon/aws-cli:2
    entrypoint: [""]

  id_tokens:
    GITLAB_OIDC_TOKEN:
      aud: sts.amazonaws.com

  script:
    - export AWS_WEB_IDENTITY_TOKEN_FILE="$CI_PROJECT_DIR/.aws-oidc-token"
    - printf '%s' "$GITLAB_OIDC_TOKEN" > "$AWS_WEB_IDENTITY_TOKEN_FILE"
    - aws sts get-caller-identity
    - aws s3api head-bucket --bucket "$TF_STATE_BUCKET"
    - rm -f "$AWS_WEB_IDENTITY_TOKEN_FILE"

  rules:
    - if: '$CI_COMMIT_BRANCH == "main"'

# 3. Generate Terraform execution plan
terraform_plan:
  stage: plan
  extends: .terraform_aws

  script:
    - terraform plan -out=tfplan

  artifacts:
    paths:
      - terraform/environments/dev/tfplan
    expire_in: 1 hour
    access: maintainer

  resource_group: ecommerce-dev-terraform

  rules:
    - if: '$CI_COMMIT_BRANCH == "main"'

# 4. Apply approved Terraform plan
terraform_apply:
  stage: apply
  extends: .terraform_aws

  script:
    - terraform apply tfplan

  needs:
    - job: terraform_plan
      artifacts: true

  resource_group: ecommerce-dev-terraform

  when: manual
  allow_failure: false

  rules:
    - if: '$CI_COMMIT_BRANCH == "main"'
"""