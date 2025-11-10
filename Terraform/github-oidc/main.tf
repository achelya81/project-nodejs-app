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

# Check if IAM Policy already exists
data "external" "check_iam_policy" {
  program = ["bash", "-c", <<-EOT
    POLICY_ARN=$(aws iam list-policies --query "Policies[?PolicyName=='${var.policy_name}'].Arn" --output text 2>/dev/null || echo "")
    if [ -n "$POLICY_ARN" ]; then
      echo "{\"arn\":\"$POLICY_ARN\",\"exists\":\"true\"}"
    else
      echo "{\"arn\":\"\",\"exists\":\"false\"}"
    fi
  EOT
  ]
}

# Local values for OIDC provider and IAM policy
locals {
  oidc_provider_exists = data.external.check_oidc_provider.result.exists == "true"
  oidc_provider_arn    = local.oidc_provider_exists ? data.external.check_oidc_provider.result.arn : aws_iam_openid_connect_provider.github_actions[0].arn
  
  policy_exists = data.external.check_iam_policy.result.exists == "true"
  policy_arn    = local.policy_exists ? data.external.check_iam_policy.result.arn : aws_iam_policy.ecr_push_policy[0].arn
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

# IAM Role for ECR Push with OIDC
resource "aws_iam_role" "ecr_github_actions" {
  name        = var.role_name
  description = "Role for GitHub Actions to push images to ECR using OIDC"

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
  }
}

# IAM Policy for ECR operations (only create if it doesn't exist)
resource "aws_iam_policy" "ecr_push_policy" {
  count = local.policy_exists ? 0 : 1

  name        = var.policy_name
  description = "Policy for GitHub Actions to push images to ECR"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ECRGetAuthorizationToken"
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken"
        ]
        Resource = "*"
      },
      {
        Sid    = "ECRRepositoryOperations"
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:GetRepositoryPolicy",
          "ecr:DescribeRepositories",
          "ecr:ListImages",
          "ecr:DescribeImages",
          "ecr:BatchGetImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:PutImage"
        ]
        Resource = "arn:aws:ecr:*:${data.aws_caller_identity.current.account_id}:repository/*"
      },
      {
        Sid    = "ECRCreateRepository"
        Effect = "Allow"
        Action = [
          "ecr:CreateRepository",
          "ecr:TagResource"
        ]
        Resource = "arn:aws:ecr:*:${data.aws_caller_identity.current.account_id}:repository/*"
      }
    ]
  })

  tags = {
    Name        = var.policy_name
    ManagedBy   = "Terraform"
    Environment = var.environment
  }
}

# Attach policy to role
resource "aws_iam_role_policy_attachment" "ecr_push_attachment" {
  role       = aws_iam_role.ecr_github_actions.name
  policy_arn = local.policy_arn
}
