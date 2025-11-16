variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "create_basic_roles" {
  description = "Whether to create basic IAM roles (cluster and node roles)"
  type        = bool
  default     = true
}

variable "create_irsa_roles" {
  description = "Whether to create IRSA roles (EBS CSI driver, ALB controller)"
  type        = bool
  default     = false
}

variable "oidc_provider_arn" {
  description = "ARN of the OIDC provider for the EKS cluster"
  type        = string
  default     = ""
}

variable "oidc_provider" {
  description = "OIDC provider URL without https://"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to IAM roles"
  type        = map(string)
  default     = {}
}
