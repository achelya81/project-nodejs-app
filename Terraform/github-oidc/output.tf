output "oidc_provider_arn" {
  description = "ARN of the GitHub OIDC provider"
  value       = aws_iam_openid_connect_provider.github_actions.arn
}

output "ecr_role_arn" {
  description = "ARN of the ECR GitHub Actions role"
  value       = aws_iam_role.ecr_github_actions.arn
}

output "ecr_role_name" {
  description = "Name of the ECR GitHub Actions role"
  value       = aws_iam_role.ecr_github_actions.name
}

output "ecr_policy_arn" {
  description = "ARN of the ECR push policy"
  value       = aws_iam_policy.ecr_push_policy.arn
}
