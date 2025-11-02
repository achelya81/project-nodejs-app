locals {
  common_tags = {
    Environment = var.environment
    CreatedBy   = "GitHub-Actions-LikeNo1Else"
    ManagedBy   = "Terraform"
    Team        = "K8-Team"
    Project     = "EKS-cluster"
  }

  vpc_tags = merge(
    local.common_tags,
    {
      Name = var.vpc_name
    }
  )

  # Auto-generate subnet CIDRs based on az_count
  public_subnet_cidrs = [
    for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 8, i + 1)
  ]

  private_subnet_cidrs = [
    for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 8, i + 10)
  ]

  # Use provided AZs or take first az_count from available zones
  availability_zones = length(var.availability_zones) > 0 ? slice(var.availability_zones, 0, var.az_count) : slice(data.aws_availability_zones.available.names, 0, var.az_count)

  # Auto-calculate min/max sizes based on desired size if not provided
  node_min_size = var.node_min_size != null ? var.node_min_size : max(1, var.node_desired_size - 1)
  node_max_size = var.node_max_size != null ? var.node_max_size : var.node_desired_size + 2
}
