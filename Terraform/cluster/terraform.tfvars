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