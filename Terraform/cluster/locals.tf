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

  # Known GitHub Actions IP ranges for public access
  github_actions_cidrs = [
    "140.82.112.0/20",   # GitHub Actions
    "143.55.64.0/20",    # GitHub Actions
    "185.199.108.0/22",  # GitHub Actions
    "192.30.252.0/22",   # GitHub API
    "4.175.114.51/32"    # GitHub Actions runner
  ]

  # Combine VM IP with GitHub Actions IPs only if VM IP is not the default
  final_public_access_cidrs = var.vm_public_ip != "0.0.0.0/0" && var.vm_public_ip != "" ? concat([var.vm_public_ip], local.github_actions_cidrs) : local.github_actions_cidrs
}
