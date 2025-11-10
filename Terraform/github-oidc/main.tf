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

# ========================================
# EKS Infrastructure Role and Policy
# (Used by setup_github_oidc.yaml and create_cluster.yaml)
# ========================================

# IAM Role for EKS Cluster Creation via Terraform
resource "aws_iam_role" "github_actions_eks_terraform" {
  name        = var.eks_role_name
  description = "Role for GitHub Actions to create EKS clusters and infrastructure using Terraform"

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
    Name        = var.eks_role_name
    ManagedBy   = "Terraform"
    Environment = var.environment
    Purpose     = "EKS cluster and infrastructure creation via Terraform"
    Workflows   = "create_cluster.yaml and setup_github_oidc.yaml"
  }
}

# IAM Policy 1: Core Infrastructure (EC2, VPC, EKS)
resource "aws_iam_policy" "eks_terraform_policy_core" {
  name        = "${var.eks_policy_name}-Core"
  description = "Core infrastructure policy for EKS cluster creation (EC2, VPC, EKS)"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "EC2VPCManagement"
        Effect = "Allow"
        Action = [
          "ec2:*Vpc*",
          "ec2:*Subnet*",
          "ec2:*InternetGateway*",
          "ec2:*NatGateway*",
          "ec2:*Address*",
          "ec2:*RouteTable*",
          "ec2:*Route",
          "ec2:*SecurityGroup*",
          "ec2:*Tags",
          "ec2:*LaunchTemplate*",
          "ec2:Describe*",
          "ec2:RunInstances",
          "ec2:TerminateInstances"
        ]
        Resource = "*"
      },
      {
        Sid    = "EKSManagement"
        Effect = "Allow"
        Action = [
          "eks:*"
        ]
        Resource = "*"
      },
      {
        Sid    = "AutoScaling"
        Effect = "Allow"
        Action = [
          "autoscaling:Describe*",
          "autoscaling:UpdateAutoScalingGroup",
          "autoscaling:*Tags"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name        = "${var.eks_policy_name}-Core"
    ManagedBy   = "Terraform"
    Environment = var.environment
  }
}

# IAM Policy 2: IAM, S3, Logs, and Supporting Services
resource "aws_iam_policy" "eks_terraform_policy_support" {
  name        = "${var.eks_policy_name}-Support"
  description = "Supporting services policy for EKS (IAM, S3, CloudWatch, Tags)"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "IAMManagement"
        Effect = "Allow"
        Action = [
          "iam:CreateRole",
          "iam:DeleteRole",
          "iam:GetRole",
          "iam:ListRoles",
          "iam:UpdateRole",
          "iam:TagRole",
          "iam:UntagRole",
          "iam:ListRoleTags",
          "iam:PutRolePolicy",
          "iam:DeleteRolePolicy",
          "iam:GetRolePolicy",
          "iam:ListRolePolicies",
          "iam:AttachRolePolicy",
          "iam:DetachRolePolicy",
          "iam:ListAttachedRolePolicies",
          "iam:UpdateAssumeRolePolicy",
          "iam:CreatePolicy",
          "iam:DeletePolicy",
          "iam:GetPolicy",
          "iam:GetPolicyVersion",
          "iam:ListPolicies",
          "iam:ListPolicyVersions",
          "iam:CreatePolicyVersion",
          "iam:DeletePolicyVersion",
          "iam:SetDefaultPolicyVersion",
          "iam:TagPolicy",
          "iam:UntagPolicy",
          "iam:PassRole",
          "iam:CreateOpenIDConnectProvider",
          "iam:DeleteOpenIDConnectProvider",
          "iam:GetOpenIDConnectProvider",
          "iam:ListOpenIDConnectProviders",
          "iam:TagOpenIDConnectProvider",
          "iam:UntagOpenIDConnectProvider",
          "iam:UpdateOpenIDConnectProviderThumbprint",
          "iam:SimulatePrincipalPolicy",
          "iam:CreateServiceLinkedRole",
          "iam:DeleteServiceLinkedRole",
          "iam:GetServiceLinkedRoleDeletionStatus",
          "iam:CreateInstanceProfile",
          "iam:DeleteInstanceProfile",
          "iam:GetInstanceProfile",
          "iam:ListInstanceProfiles",
          "iam:ListInstanceProfilesForRole",
          "iam:AddRoleToInstanceProfile",
          "iam:RemoveRoleFromInstanceProfile"
        ]
        Resource = "*"
      },
      {
        Sid    = "S3Management"
        Effect = "Allow"
        Action = [
          "s3:*"
        ]
        Resource = [
          "arn:aws:s3:::*",
          "arn:aws:s3:::*/*"
        ]
      },
      {
        Sid    = "CloudWatchLogs"
        Effect = "Allow"
        Action = [
          "logs:*LogGroup",
          "logs:*Tags*",
          "logs:*RetentionPolicy"
        ]
        Resource = "arn:aws:logs:*:*:log-group:/aws/eks/*"
      },
      {
        Sid    = "SupportingServices"
        Effect = "Allow"
        Action = [
          "sts:GetCallerIdentity",
          "tag:*",
          "kms:CreateGrant",
          "kms:DescribeKey",
          "kms:ListAliases"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name        = "${var.eks_policy_name}-Support"
    ManagedBy   = "Terraform"
    Environment = var.environment
  }
}

# Attach both policies to the role
resource "aws_iam_role_policy_attachment" "eks_terraform_attachment_core" {
  role       = aws_iam_role.github_actions_eks_terraform.name
  policy_arn = aws_iam_policy.eks_terraform_policy_core.arn
}

resource "aws_iam_role_policy_attachment" "eks_terraform_attachment_support" {
  role       = aws_iam_role.github_actions_eks_terraform.name
  policy_arn = aws_iam_policy.eks_terraform_policy_support.arn
}
