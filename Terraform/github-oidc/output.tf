output "oidc_provider_arn" {
  description = "ARN of the GitHub OIDC provider"
  value       = local.oidc_provider_arn
}

output "oidc_provider_status" {
  description = "Whether OIDC provider was created or already existed"
  value       = local.oidc_provider_exists ? "already-existed" : "newly-created"
}

output "s3_terraform_role_arn" {
  description = "ARN of the S3 Terraform role for create_bucket.yaml"
  value       = aws_iam_role.github_actions_s3_terraform.arn
}

output "s3_terraform_role_name" {
  description = "Name of the S3 Terraform role"
  value       = aws_iam_role.github_actions_s3_terraform.name
}

output "s3_terraform_policy_arn" {
  description = "ARN of the S3 Terraform policy"
  value       = aws_iam_policy.s3_terraform_policy.arn
}

output "s3_terraform_policy_name" {
  description = "Name of the S3 Terraform policy"
  value       = aws_iam_policy.s3_terraform_policy.name
}

output "authorized_repository_pattern" {
  description = "GitHub repository pattern authorized to assume this role"
  value       = "repo:${var.github_org}/${var.github_repo}:*"
}

output "aws_account_id" {
  description = "AWS Account ID where resources are created"
  value       = data.aws_caller_identity.current.account_id
}

# EKS Infrastructure Outputs
output "eks_terraform_role_arn" {
  description = "ARN of the EKS Terraform role for create_cluster.yaml"
  value       = aws_iam_role.github_actions_eks_terraform.arn
}

output "eks_terraform_role_name" {
  description = "Name of the EKS Terraform role"
  value       = aws_iam_role.github_actions_eks_terraform.name
}

output "eks_terraform_policy_arn" {
  description = "ARN of the EKS Terraform policy"
  value       = aws_iam_policy.eks_terraform_policy.arn
}

output "eks_terraform_policy_name" {
  description = "Name of the EKS Terraform policy"
  value       = aws_iam_policy.eks_terraform_policy.name
}
