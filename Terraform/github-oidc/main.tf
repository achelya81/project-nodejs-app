terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"  # IAM is global, region doesn't matter
}

# Data source to get current AWS account ID
data "aws_caller_identity" "current" {}

# Check if GitHub OIDC Provider already exists
data "external" "check_oidc_provider" {
  program = ["bash", "-c", <<-EOT
    OIDC_ARN=$(aws iam list-open-id-connect-providers --query "OpenIDConnectProviderList[?contains(Arn, 'token.actions.githubusercontent.com')].Arn" --output text 2>/dev/null || echo "")
    if [ -n "$OIDC_ARN" ]; then
      echo "{\"arn\":\"$OIDC_ARN\",\"exists\":\"true\"}"
    else
      echo "{\"arn\":\"\",\"exists\":\"false\"}"
    fi
  EOT
  ]
}

# Local values for OIDC provider
locals {
  oidc_provider_exists = data.external.check_oidc_provider.result.exists == "true"
  oidc_provider_arn    = local.oidc_provider_exists ? data.external.check_oidc_provider.result.arn : aws_iam_openid_connect_provider.github_actions[0].arn
}

# GitHub OIDC Provider (only create if it doesn't exist)
resource "aws_iam_openid_connect_provider" "github_actions" {
  count = local.oidc_provider_exists ? 0 : 1

  url = "https://token.actions.githubusercontent.com"

  client_id_list = [
    "sts.amazonaws.com"
  ]

  thumbprint_list = [
    "6938fd4d98bab03faadb97b34396831e3780aea1",
    "1c58a3a8518e8759bf075b76b750d4f2df264fcd"
  ]

  tags = {
    Name        = "GitHub-Actions-OIDC-Provider"
    ManagedBy   = "Terraform"
    Environment = var.environment
  }
}

# IAM Role for S3 Bucket Creation via Terraform
resource "aws_iam_role" "github_actions_s3_terraform" {
  name        = var.role_name
  description = "Role for GitHub Actions to create S3 buckets using Terraform"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = local.oidc_provider_arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          StringLike = {
            "token.actions.githubusercontent.com:sub" = "repo:${var.github_org}/${var.github_repo}:*"
          }
        }
      }
    ]
  })

  tags = {
    Name        = var.role_name
    ManagedBy   = "Terraform"
    Environment = var.environment
    Purpose     = "S3 bucket creation via Terraform"
    Workflows   = "create_bucket.yaml"
  }
}

# IAM Policy for S3 Bucket Creation via Terraform
resource "aws_iam_policy" "s3_terraform_policy" {
  name        = var.policy_name
  description = "Policy for GitHub Actions to create and manage S3 buckets using Terraform"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "S3BucketManagement"
        Effect = "Allow"
        Action = [
          "s3:CreateBucket",
          "s3:DeleteBucket",
          "s3:ListBucket",
          "s3:GetBucketLocation",
          "s3:GetBucketVersioning",
          "s3:PutBucketVersioning",
          "s3:GetBucketAcl",
          "s3:PutBucketAcl",
          "s3:GetBucketPolicy",
          "s3:PutBucketPolicy",
          "s3:DeleteBucketPolicy",
          "s3:GetBucketPublicAccessBlock",
          "s3:PutBucketPublicAccessBlock",
          "s3:DeleteBucketPublicAccessBlock",
          "s3:GetEncryptionConfiguration",
          "s3:PutEncryptionConfiguration",
          "s3:DeleteBucketEncryption",
          "s3:GetBucketTagging",
          "s3:PutBucketTagging",
          "s3:GetBucketLogging",
          "s3:PutBucketLogging",
          "s3:GetBucketCORS",
          "s3:PutBucketCORS",
          "s3:DeleteBucketCORS",
          "s3:GetBucketWebsite",
          "s3:PutBucketWebsite",
          "s3:DeleteBucketWebsite",
          "s3:GetBucketNotification",
          "s3:PutBucketNotification",
          "s3:GetBucketLifecycleConfiguration",
          "s3:GetLifecycleConfiguration",
          "s3:PutBucketLifecycleConfiguration",
          "s3:PutLifecycleConfiguration",
          "s3:DeleteBucketLifecycle",
          "s3:GetReplicationConfiguration",
          "s3:PutReplicationConfiguration",
          "s3:DeleteReplicationConfiguration",
          "s3:GetAccelerateConfiguration",
          "s3:PutAccelerateConfiguration",
          "s3:GetBucketRequestPayment",
          "s3:PutBucketRequestPayment",
          "s3:GetBucketObjectLockConfiguration",
          "s3:PutBucketObjectLockConfiguration",
          "s3:GetBucketOwnershipControls",
          "s3:PutBucketOwnershipControls",
          "s3:DeleteBucketOwnershipControls",
          "s3:*"
        ]
        Resource = "arn:aws:s3:::*"
      },
      {
        Sid    = "S3ObjectOperations"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListObjectVersions",
          "s3:GetObjectVersion",
          "s3:DeleteObjectVersion",
          "s3:GetObjectAcl",
          "s3:PutObjectAcl",
          "s3:GetObjectAttributes",
          "s3:GetObjectVersionAttributes",
          "s3:RestoreObject"
        ]
        Resource = "arn:aws:s3:::*/*"
      },
      {
        Sid    = "S3ListAllBuckets"
        Effect = "Allow"
        Action = [
          "s3:ListAllMyBuckets",
          "s3:HeadBucket",
          "s3:GetBucketLocation"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name        = var.policy_name
    ManagedBy   = "Terraform"
    Environment = var.environment
    Purpose     = "S3 bucket creation via Terraform"
  }
}

# Attach S3 Terraform Policy to Role
resource "aws_iam_role_policy_attachment" "s3_terraform_attachment" {
  role       = aws_iam_role.github_actions_s3_terraform.name
  policy_arn = aws_iam_policy.s3_terraform_policy.arn
}
