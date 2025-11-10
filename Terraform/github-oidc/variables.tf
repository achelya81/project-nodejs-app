variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "github_org" {
  description = "GitHub organization or username"
  type        = string
  default     = "K8-Team"
}

variable "github_repo" {
  description = "GitHub repository name (use * for all repos in org)"
  type        = string
  default     = "*"
}

variable "role_name" {
  description = "IAM role name to create"
  type        = string
  default     = "Role-GitHubActionsTerraformToS3bucket"
}

variable "policy_name" {
  description = "IAM policy name to create"
  type        = string
  default     = "CustomGitHubActionsTerraformToS3Policy"
}

variable "eks_role_name" {
  description = "IAM role name for EKS infrastructure creation"
  type        = string
  default     = "Role-GitHubActionsTerraformEKSInfra"
}

variable "eks_policy_name" {
  description = "IAM policy name for EKS infrastructure creation"
  type        = string
  default     = "CustomGitHubActionsTerraformEKSInfraPolicy"
}
