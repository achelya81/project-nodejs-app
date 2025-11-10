variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "github_org" {
  description = "GitHub organization or username"
  type        = string
}

variable "github_repo" {
  description = "GitHub repository name"
  type        = string
}

variable "role_name" {
  description = "IAM role name to create"
  type        = string
  default     = "Role-GitHubActionsECRPushToRepo-api"
}

variable "policy_name" {
  description = "IAM policy name to create"
  type        = string
  default     = "ECR-GitHub-Actions-Push-Policy"
}
