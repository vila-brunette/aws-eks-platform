#!/usr/bin/env bash
# bootstrap.sh — Run once per environment to create Terraform remote state backend
# Usage: ./bootstrap.sh <environment> [aws-region]
# Example: ./bootstrap.sh prod us-east-1

set -euo pipefail

ENVIRONMENT="${1:?Usage: ./bootstrap.sh <environment> [region]}"
REGION="${2:-us-east-1}"
BUCKET="platform-terraform-state-${ENVIRONMENT}"
TABLE="platform-terraform-locks"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

echo "==> Bootstrapping Terraform backend for environment: ${ENVIRONMENT}"
echo "    Account: ${ACCOUNT_ID}"
echo "    Bucket:  ${BUCKET}"
echo "    Table:   ${TABLE}"
echo "    Region:  ${REGION}"
echo ""

# Create S3 bucket
if aws s3api head-bucket --bucket "${BUCKET}" 2>/dev/null; then
  echo "✓ S3 bucket already exists: ${BUCKET}"
else
  echo "--> Creating S3 bucket: ${BUCKET}"
  aws s3api create-bucket \
    --bucket "${BUCKET}" \
    --region "${REGION}" \
    $([ "${REGION}" != "us-east-1" ] && echo "--create-bucket-configuration LocationConstraint=${REGION}" || echo "")

  # Enable versioning
  aws s3api put-bucket-versioning \
    --bucket "${BUCKET}" \
    --versioning-configuration Status=Enabled

  # Enable server-side encryption
  aws s3api put-bucket-encryption \
    --bucket "${BUCKET}" \
    --server-side-encryption-configuration '{
      "Rules": [{
        "ApplyServerSideEncryptionByDefault": {
          "SSEAlgorithm": "AES256"
        }
      }]
    }'

  # Block all public access
  aws s3api put-public-access-block \
    --bucket "${BUCKET}" \
    --public-access-block-configuration \
      "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"

  echo "✓ S3 bucket created and hardened: ${BUCKET}"
fi

# Create DynamoDB table for state locking (shared across environments)
if aws dynamodb describe-table --table-name "${TABLE}" --region "${REGION}" 2>/dev/null; then
  echo "✓ DynamoDB lock table already exists: ${TABLE}"
else
  echo "--> Creating DynamoDB lock table: ${TABLE}"
  aws dynamodb create-table \
    --table-name "${TABLE}" \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --region "${REGION}"

  aws dynamodb wait table-exists --table-name "${TABLE}" --region "${REGION}"
  echo "✓ DynamoDB lock table created: ${TABLE}"
fi

echo ""
echo "✓ Bootstrap complete. You can now run:"
echo ""
echo "  cd environments/${ENVIRONMENT}"
echo "  terraform init -backend-config=backend.hcl"
echo ""
