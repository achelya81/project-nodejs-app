locals {
  common_tags = {
    Environment = var.environment
    CreatedBy   = "GitHub-Actions-LikeNo1Else"
    ManagedBy   = "GitHub-Actions-LikeNo1Else"
    Team        = "K8-Team"
    Project     = "EKS-cluster"
  }

  vpc_tags = merge(
    local.common_tags,
    {
      Name = var.vpc_name
    }
  )
}
