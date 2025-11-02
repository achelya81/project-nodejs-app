locals {
  common_tags = {
    Environment = var.environment
    CreatedBy   = "GitHub-Actions-LikeNo1Else"
    ManagedBy   = "Terraform"
    Team        = "K8-Team"
    Project     = "EKS-cluster"
  }
}
