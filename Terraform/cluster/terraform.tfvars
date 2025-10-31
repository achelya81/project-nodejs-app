# VPC Configuration
vpc_name = "eks-cluster-vpc"
vpc_cidr = "10.0.0.0/16"

# Subnet Configuration (4 subnets across 2 AZs)
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]

# EKS Configuration
cluster_name = "eks-cluster"

# NAT Gateway
enable_nat_gateway = true

# Environment
environment = "dev"
