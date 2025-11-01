# VPC Configuration
vpc_name = "eks-cluster-vpc"
vpc_cidr = "10.0.0.0/16"

# Availability Zones Configuration
az_count = 2  

# EKS Configuration
cluster_name = "eks-cluster"

# NAT Gateway
enable_nat_gateway = true

# Environment
environment = "dev"

# Ingress Ports 
ingress_ports = [22, 80, 443]
