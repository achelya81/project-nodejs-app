output "oidc_provider_arn" {
  description = "ARN of the GitHub OIDC provider"
  value       = local.oidc_provider_arn
}

output "oidc_provider_status" {
  description = "Whether OIDC provider was created or already existed"
  value       = local.oidc_provider_exists ? "already-existed" : "newly-created"
}

output "ecr_role_arn" {
  description = "ARN of the ECR GitHub Actions role"
  value       = aws_iam_role.ecr_github_actions.arn
}

output "ecr_role_name" {
  description = "Name of the ECR GitHub Actions role"
  value       = aws_iam_role.ecr_github_actions.name
}

output "ecr_role_full_arn" {
  description = "Full ARN of the ECR GitHub Actions role"
  value       = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${var.role_name}"
}

output "ecr_policy_arn" {
  description = "ARN of the ECR push policy"
  value       = local.policy_arn
}

output "ecr_policy_status" {
  description = "Whether ECR policy was created or already existed"
  value       = local.policy_exists ? "already-existed" : "newly-created"
}
