locals {
  common_tags = {
    Environment = var.environment
    CreatedBy   = "GitHub-Actions-LikeNo1Else"
    ManagedBy   = "Terraform"
    Team        = "K8-Team"
    Project     = "EKS-cluster"
  }

  s3_bucket_tags = merge(
    local.common_tags,
    {
      Name = var.bucket_name
    }
  )

  vpc_tags = merge(
    local.common_tags,
    {
      Name = var.vpc_name
    }
  )
}