1 - Create AWS profile
2 - export AWS_PROFILE=profile_name
3 - aws sts get-caller-identity
4 - Creating the S3 bucket for Terraform state

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket "$BUCKET_NAME" \
  --versioning-configuration Status=Enabled

# Enable default encryption
aws s3api put-bucket-encryption \
  --bucket "$BUCKET_NAME" \
  --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

# Block all public access
aws s3api put-public-access-block \
  --bucket "$BUCKET_NAME" \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

# Require TLS for S3 requests
aws s3api put-bucket-policy \
  --bucket "$BUCKET_NAME" \
  --policy "{
    \"Version\": \"2012-10-17\",
    \"Statement\": [{
      \"Sid\": \"DenyInsecureTransport\",
      \"Effect\": \"Deny\",
      \"Principal\": \"*\",
      \"Action\": \"s3:*\",
      \"Resource\": [
        \"arn:aws:s3:::$BUCKET_NAME\",
        \"arn:aws:s3:::$BUCKET_NAME/*\"
      ],
      \"Condition\": {
        \"Bool\": {\"aws:SecureTransport\": \"false\"}
      }
    }]
  }"

5 - Gitlab OIDC IAM Role must have permissions to read and write the state object and manage the .tflock object.
To do this, we need to configure Gitlab OIDC in AWS.

>> Open AWS console and navigate to IAM > Identitry providers > Add provider > Select OpenID Connect > Provider URL: https://gitlab.com > Audience: sts.amazonaws.com > Create provider 

# Create the GitLab Terraform IAM role.
Role name : gitlab-ecommerce-terraform-dev

Create role trust relationship policy : 

{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::<AWS_ACCOUNT_ID>:oidc-provider/gitlab.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "gitlab.com:aud": "sts.amazonaws.com",
          "gitlab.com:sub": "project_path:<GROUP_OR_USERNAME>/aws-eks-ecommerce-devsecops:ref_type:branch:ref:main"
        }
      }
    }
  ]
}

# Attach a least-privilege S3 policy

{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ListStateBucket",
      "Effect": "Allow",
      "Action": [
        "s3:ListBucket"
      ],
      "Resource": "arn:aws:s3:::<BUCKET_NAME>"
    },
    {
      "Sid": "ReadWriteState",
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject"
      ],
      "Resource": "arn:aws:s3:::<BUCKET_NAME>/dev/bootstrap/terraform.tfstate"
    },
    {
      "Sid": "ManageStateLock",
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject"
      ],
      "Resource": "arn:aws:s3:::<BUCKET_NAME>/dev/bootstrap/terraform.tfstate.tflock"
    }
  ]
}

# Set up GitLab CI/CD variables
in GitLab, navigate to Settings → CI/CD → Variables and add:
Key : AWS_ROLE_ARN
Value : arn:aws:iam::<AWS_ACCOUNT_ID>:role/gitlab-ecommerce-terraform-dev

Key : TF_STATE_BUCKET
Value : <BUCKET_NAME>

Both variables should be available to the protected main branch. Configure main as a protected branch in GitLab.

# Create .gitlab-ci.yml at the repository root.

# Push the files to GitLab