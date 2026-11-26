#!/bin/bash
set -e # Exit immediately if any command fails

CI_USER_ARN="arn:aws:iam::${ACCOUNT_ID}:user/your-ci-user"

# Variables - Adjust these to match your account configuration
aws iam create-role \
  --role-name TerraformDeployRole \
  --assume-role-policy-document "{
    \"Version\": \"2012-10-17\",
    \"Statement\": [{
      \"Effect\": \"Allow\",\
      \"Principal\": { \"AWS\": \"arn:aws:iam::${AWS_ACCOUNT_ID}:user/your-ci-user\" },
      \"Action\": \"sts:AssumeRole\"
    }]
  }"

echo "Bootstrapping..."

# 1. Create the S3 Bucket for Remote State Tracking
echo "Creating S3 Bucket: ${STATE_BUCKET}..."
aws s3api create-bucket \
  --bucket "${STATE_BUCKET}" \
  --region "${REGION}" \
  --create-bucket-configuration LocationConstraint="${REGION}" 2>/dev/null || echo "Bucket might already exist, proceeding..."

# Enforce explicit server-side encryption for the state definitions
aws s3api put-bucket-encryption \
  --bucket "${STATE_BUCKET}" \
  --server-side-encryption-configuration '{
    "Rules": [{"ApplyServerSideEncryptionByDefault": {"SSEAlgorithm": "aws:kms"}}]
  }'

# Enable versioning so you can roll back your infrastructure if state corrupts
aws s3api put-bucket-versioning \
  --bucket "${STATE_BUCKET}" \
  --versioning-configuration Status=Enabled

# Block all public exposure to the backend configuration files
aws s3api put-public-access-block \
  --bucket "${STATE_BUCKET}" \
  --public-access-block-configuration "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"

# 2. Create the DynamoDB Table for Distributed State Locking
echo "Creating DynamoDB Lock Table: ${LOCK_TABLE}..."
aws dynamodb create-table \
  --table-name "${LOCK_TABLE}" \
  --region "${REGION}" \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST 2>/dev/null || echo "Table might already exist, proceeding..."

# 3. Create the Administrative IAM Deployment Role
echo "Provisioning TerraformDeployRole..."
aws iam create-role \
  --role-name TerraformDeployRole \
  --assume-role-policy-document "{
    \"Version\": \"2012-10-17\",\
    \"Statement\": [{
      \"Effect\": \"Allow\",
      \"Principal\": { \"AWS\": \"${CI_USER_ARN}\" },
      \"Action\": \"sts:AssumeRole\"
    }]
  }" 2>/dev/null || echo "IAM Role already exists, proceeding..."

# 4. Attach Scoped Resource Controls directly to the Role
echo "Injecting Infrastructure Access Controls..."
aws iam put-role-policy \
  --role-name TerraformDeployRole \
  --policy-name TerraformStateAndLockManagement \
  --policy-document "{
    \"Version\": \"2012-10-17\",
    \"Statement\": [
      {
        \"Effect\": \"Allow\",
        \"Action\": [
          \"dynamodb:GetItem\",
          \"dynamodb:PutItem\",
          \"dynamodb:DeleteItem\"
        ],
        \"Resource\": \"arn:aws:dynamodb:${REGION}:${ACCOUNT_ID}:table/${LOCK_TABLE}\"
      },
      {
        \"Effect\": \"Allow\",
        \"Action\": [
          \"s3:GetObject\",\
          \"s3:PutObject\",
          \"s3:ListBucket\"
        ],
        \"Resource\": [
          \"arn:aws:s3:::${STATE_BUCKET}\",
          \"arn:aws:s3:::${STATE_BUCKET}/*\"
        ]
      }
    ]
  }"

echo "Bootstrap Complete. Remote state store is initialized."
