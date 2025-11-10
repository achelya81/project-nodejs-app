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
