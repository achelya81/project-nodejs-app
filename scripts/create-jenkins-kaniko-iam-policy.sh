#!/bin/bash

# Script to create Jenkins Kaniko IAM policy and role with full ECR permissions
# Run this from your bastion VM with AWS credentials configured

set -e

# Configuration
IAM_POLICY_NAME="Policy-JenkinsKanikopushECR"
IAM_ROLE_NAME="Role-JenkinsKanikopushECR"
AWS_REGION="${AWS_REGION:-us-east-1}"
CLUSTER_NAME="${CLUSTER_NAME:-my-eks-cluster}"
NAMESPACE="jenkins"
SERVICE_ACCOUNT_NAME="jenkins-kaniko"

echo "=========================================="
echo "Creating Jenkins Kaniko IAM Policy & Role"
echo "=========================================="
echo ""

# Get AWS Account ID
echo "Getting AWS Account ID..."
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "AWS Account ID: $AWS_ACCOUNT_ID"
echo ""

# Get OIDC provider
echo "Getting EKS OIDC provider..."
OIDC_PROVIDER=$(aws eks describe-cluster --name "$CLUSTER_NAME" --region "$AWS_REGION" --query "cluster.identity.oidc.issuer" --output text | sed -e "s/^https:\/\///")
OIDC_PROVIDER_ARN="arn:aws:iam::${AWS_ACCOUNT_ID}:oidc-provider/${OIDC_PROVIDER}"
echo "OIDC Provider: $OIDC_PROVIDER"
echo ""

# Create IAM policy document
echo "Creating IAM policy document..."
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

# Create or update IAM policy
POLICY_ARN="arn:aws:iam::${AWS_ACCOUNT_ID}:policy/${IAM_POLICY_NAME}"
echo "Checking if policy exists..."
if aws iam get-policy --policy-arn "$POLICY_ARN" 2>/dev/null; then
    echo "Policy already exists, updating..."
    
    CURRENT_VERSION=$(aws iam get-policy --policy-arn "$POLICY_ARN" --query 'Policy.DefaultVersionId' --output text)
    
    aws iam create-policy-version \
        --policy-arn "$POLICY_ARN" \
        --policy-document file:///tmp/jenkins-kaniko-ecr-policy.json \
        --set-as-default
    
    aws iam delete-policy-version \
        --policy-arn "$POLICY_ARN" \
        --version-id "$CURRENT_VERSION" 2>/dev/null || true
    
    echo "Policy updated: $POLICY_ARN"
else
    echo "Creating new policy..."
    aws iam create-policy \
        --policy-name "$IAM_POLICY_NAME" \
        --policy-document file:///tmp/jenkins-kaniko-ecr-policy.json \
        --description "IAM policy for Jenkins Kaniko pods to access ECR"
    
    echo "Policy created: $POLICY_ARN"
fi
echo ""

# Create trust relationship document
echo "Creating trust relationship document..."
cat > /tmp/trust-relationship.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "${OIDC_PROVIDER_ARN}"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "${OIDC_PROVIDER}:sub": "system:serviceaccount:${NAMESPACE}:${SERVICE_ACCOUNT_NAME}",
          "${OIDC_PROVIDER}:aud": "sts.amazonaws.com"
        }
      }
    }
  ]
}
EOF

# Create or update IAM role
ROLE_ARN="arn:aws:iam::${AWS_ACCOUNT_ID}:role/${IAM_ROLE_NAME}"
echo "Checking if role exists..."
if aws iam get-role --role-name "$IAM_ROLE_NAME" 2>/dev/null; then
    echo "Role already exists, updating trust relationship..."
    
    aws iam update-assume-role-policy \
        --role-name "$IAM_ROLE_NAME" \
        --policy-document file:///tmp/trust-relationship.json
    
    echo "Trust relationship updated"
else
    echo "Creating new role..."
    aws iam create-role \
        --role-name "$IAM_ROLE_NAME" \
        --assume-role-policy-document file:///tmp/trust-relationship.json \
        --description "IAM role for Jenkins Kaniko pods to access ECR"
    
    echo "Role created: $ROLE_ARN"
fi
echo ""

# Attach policy to role
echo "Attaching policy to role..."
aws iam attach-role-policy \
    --role-name "$IAM_ROLE_NAME" \
    --policy-arn "$POLICY_ARN" 2>/dev/null || echo "Policy already attached"
echo ""

# Create Kubernetes service account
echo "Creating Kubernetes service account..."
kubectl apply -f - <<EOF
apiVersion: v1
kind: ServiceAccount
metadata:
  name: $SERVICE_ACCOUNT_NAME
  namespace: $NAMESPACE
  annotations:
    eks.amazonaws.com/role-arn: $ROLE_ARN
EOF

echo "Service account created/updated"
echo ""

# Verify
echo "Verifying setup..."
echo ""
echo "IAM Policy:"
aws iam get-policy --policy-arn "$POLICY_ARN" --query 'Policy.[PolicyName,Arn,DefaultVersionId]' --output table
echo ""
echo "IAM Role:"
aws iam get-role --role-name "$IAM_ROLE_NAME" --query 'Role.[RoleName,Arn]' --output table
echo ""
echo "Kubernetes Service Account:"
kubectl get sa "$SERVICE_ACCOUNT_NAME" -n "$NAMESPACE" -o yaml | grep -A 2 "annotations:"
echo ""

echo "=========================================="
echo "SUCCESS: Setup completed!"
echo "=========================================="
echo ""
echo "Configuration:"
echo "  Policy ARN: $POLICY_ARN"
echo "  Role ARN: $ROLE_ARN"
echo "  Service Account: $NAMESPACE/$SERVICE_ACCOUNT_NAME"
echo ""
echo "Permissions granted:"
echo "  - Get ECR authorization token"
echo "  - Push images to ECR"
echo "  - Pull images from ECR"
echo "  - Create ECR repositories"
echo "  - Delete images from ECR"
echo ""
echo "Your Jenkins pipelines should now work correctly!"
echo ""

# Cleanup
rm -f /tmp/jenkins-kaniko-ecr-policy.json /tmp/trust-relationship.json
