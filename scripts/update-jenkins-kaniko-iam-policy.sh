#!/bin/bash

# Script to update Jenkins Kaniko IAM policy with BatchDeleteImage permission
# Run this from your bastion VM with AWS credentials configured

set -e

# Configuration
IAM_POLICY_NAME="Policy-JenkinsKanikopushECR"
AWS_REGION="${AWS_REGION:-us-east-1}"

echo "=========================================="
echo "Updating Jenkins Kaniko IAM Policy"
echo "=========================================="
echo ""

# Get AWS Account ID
echo "Getting AWS Account ID..."
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "AWS Account ID: $AWS_ACCOUNT_ID"
echo ""

# Policy ARN
POLICY_ARN="arn:aws:iam::${AWS_ACCOUNT_ID}:policy/${IAM_POLICY_NAME}"

# Check if policy exists
echo "Checking if policy exists..."
if ! aws iam get-policy --policy-arn "$POLICY_ARN" 2>/dev/null; then
    echo "ERROR: Policy $IAM_POLICY_NAME does not exist!"
    echo "Please run the deploy_jenkins.yaml workflow first to create the policy."
    exit 1
fi
echo "Policy found: $POLICY_ARN"
echo ""

# Create updated policy document
echo "Creating updated policy document..."
cat > /tmp/jenkins-kaniko-ecr-policy.json <<'EOF'
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ecr:GetAuthorizationToken",
        "ecr:BatchCheckLayerAvailability",
        "ecr:GetDownloadUrlForLayer",
        "ecr:BatchGetImage",
        "ecr:PutImage",
        "ecr:InitiateLayerUpload",
        "ecr:UploadLayerPart",
        "ecr:CompleteLayerUpload",
        "ecr:CreateRepository",
        "ecr:DescribeRepositories",
        "ecr:BatchDeleteImage"
      ],
      "Resource": "*"
    }
  ]
}
EOF

echo "Policy document created"
echo ""

# Get current default version
echo "Getting current policy version..."
CURRENT_VERSION=$(aws iam get-policy --policy-arn "$POLICY_ARN" --query 'Policy.DefaultVersionId' --output text)
echo "Current default version: $CURRENT_VERSION"
echo ""

# Create new policy version
echo "Creating new policy version..."
NEW_VERSION=$(aws iam create-policy-version \
    --policy-arn "$POLICY_ARN" \
    --policy-document file:///tmp/jenkins-kaniko-ecr-policy.json \
    --set-as-default \
    --query 'PolicyVersion.VersionId' \
    --output text)

echo "New policy version created: $NEW_VERSION"
echo ""

# Delete old version (keep only latest)
echo "Deleting old policy version..."
if aws iam delete-policy-version \
    --policy-arn "$POLICY_ARN" \
    --version-id "$CURRENT_VERSION" 2>/dev/null; then
    echo "Old version $CURRENT_VERSION deleted"
else
    echo "Note: Could not delete old version (may be the only version)"
fi
echo ""

# Verify the update
echo "Verifying policy update..."
aws iam get-policy-version \
    --policy-arn "$POLICY_ARN" \
    --version-id "$NEW_VERSION" \
    --query 'PolicyVersion.Document' \
    --output json | jq .

echo ""
echo "=========================================="
echo "SUCCESS: Policy updated successfully!"
echo "=========================================="
echo ""
echo "Policy ARN: $POLICY_ARN"
echo "New Version: $NEW_VERSION"
echo ""
echo "The jenkins-kaniko service account now has permission to:"
echo "  - Create ECR repositories"
echo "  - Push images to ECR"
echo "  - Delete images from ECR (NEW)"
echo ""
echo "Your Jenkins pipelines should now complete successfully!"
echo ""

# Cleanup
rm -f /tmp/jenkins-kaniko-ecr-policy.json
