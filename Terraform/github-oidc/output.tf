output "oidc_provider_arn" {
  description = "ARN of the GitHub OIDC provider"
  value       = local.oidc_provider_arn
}

output "oidc_provider_status" {
  description = "Whether OIDC provider was created or already existed"
  value       = local.oidc_provider_exists ? "already-existed" : "newly-created"
}

output "eks_terraform_role_arn" {
  description = "ARN of the EKS Terraform role for setup_github_oidc.yaml and create_cluster.yaml"
  value       = aws_iam_role.github_actions_eks_terraform.arn
}

output "eks_terraform_role_name" {
  description = "Name of the EKS Terraform role"
  value       = aws_iam_role.github_actions_eks_terraform.name
}

output "eks_terraform_policy_core_arn" {
  description = "ARN of the EKS Terraform core policy"
  value       = aws_iam_policy.eks_terraform_policy_core.arn
}

output "eks_terraform_policy_core_name" {
  description = "Name of the EKS Terraform core policy"
  value       = aws_iam_policy.eks_terraform_policy_core.name
}

output "eks_terraform_policy_support_arn" {
  description = "ARN of the EKS Terraform support policy"
  value       = aws_iam_policy.eks_terraform_policy_support.arn
}

output "eks_terraform_policy_support_name" {
  description = "Name of the EKS Terraform support policy"
  value       = aws_iam_policy.eks_terraform_policy_support.name
}

output "authorized_repository_pattern" {
  description = "GitHub repository pattern authorized to assume this role"
  value       = "repo:${var.github_org}/${var.github_repo}:*"
}

output "aws_account_id" {
  description = "AWS Account ID where resources are created"
  value       = data.aws_caller_identity.current.account_id
}
