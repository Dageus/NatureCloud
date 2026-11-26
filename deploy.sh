#!/bin/bash

# Create role
aws iam create-role \
  --role-name TerraformDeployRole \
  --assume-role-policy-document '{
    "Version": "2012-10-17",
    "Statement": [{
      "Effect": "Allow",
      "Principal": { "AWS": "arn:aws:iam::123456789:user/your-ci-user" },
      "Action": "sts:AssumeRole"
    }]
  }'

# Give it permissions
aws iam attach-role-policy \
  --role-name TerraformDeployRole \
  --policy-arn arn:aws:managed-policy/AdministratorAccess  # scope this down in prod

# Save essential variables to SSM
