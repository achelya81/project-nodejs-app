# VPC Configuration
vpc_name = "vpc-eks-cluster"
vpc_cidr = "10.0.0.0/16"
az_count = 2
enable_nat_gateway = true
ingress_ports = [22, 80, 443]

# EKS Configuration
cluster_name         = "eks-cluster"
cluster_version      = "1.28"
node_group_name      = "eks-nodes"
node_desired_size    = 2
node_instance_types  = ["t2.micro"]
node_disk_size       = 20

# Environment
environment = "dev"

# Cluster Access - Set your IAM username here for admin access
cluster_creator_user = "eks-terraform-user"

# Bastion VM IP - EKS cluster will be accessible ONLY from this IP via public endpoint
# Replace with your actual Bastion VM public IP in CIDR format
bastion_vm_ip = "0.0.0.0/32"  # CHANGE THIS to your Bastion VM IP (e.g., "54.123.45.67/32")

# GitHub Actions IP ranges for CI/CD access to the cluster
github_actions_cidrs = [
  "140.82.112.0/20",   # GitHub Actions
  "143.55.64.0/20",    # GitHub Actions
  "185.199.108.0/22",  # GitHub Actions
  "192.30.252.0/22",   # GitHub API
  "4.175.114.51/32"    # GitHub Actions runner
]

