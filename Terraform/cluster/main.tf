terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}


provider "aws" {
  region = var.aws_region
}

# VPC Module
module "vpc" {
  source = "../modules/vpc"

  vpc_name              = var.vpc_name
  vpc_cidr              = var.vpc_cidr
  az_count              = var.az_count
  availability_zones    = var.availability_zones
  enable_nat_gateway    = var.enable_nat_gateway
  enable_dns_hostnames  = var.enable_dns_hostnames
  enable_dns_support    = var.enable_dns_support
  cluster_name          = var.cluster_name
  allowed_ingress_ports = var.ingress_ports
  tags = local.vpc_tags
}

# IAM Roles Module (Basic roles without OIDC)
module "iam_roles_basic" {
  source = "../modules/iam-roles"

  cluster_name       = var.cluster_name
  create_basic_roles = true
  create_irsa_roles  = false
  tags               = local.common_tags
}

# IAM Roles with OIDC (for EBS CSI Driver and Load Balancer Controller)
module "iam_roles_oidc" {
  source = "../modules/iam-roles"

  cluster_name       = var.cluster_name
  create_basic_roles = false
  create_irsa_roles  = true
  oidc_provider_arn  = module.eks.oidc_provider_arn
  oidc_provider      = module.eks.oidc_provider
  tags               = local.common_tags

  depends_on = [module.eks]
}

# EKS Module
module "eks" {
  source = "../modules/eks"

  cluster_name               = var.cluster_name
  cluster_version            = var.cluster_version
  subnet_ids                 = module.vpc.private_subnet_ids
  cluster_role_arn           = module.iam_roles_basic.eks_cluster_role_arn
  cluster_security_group_id  = module.vpc.eks_cluster_security_group_id
  node_role_arn              = module.iam_roles_basic.eks_nodes_role_arn
  node_group_name            = var.node_group_name
  node_desired_size          = var.node_desired_size
  node_min_size              = var.node_min_size
  node_max_size              = var.node_max_size
  node_instance_types        = var.node_instance_types
  node_disk_size             = var.node_disk_size
  enable_cluster_log_types   = var.enable_cluster_log_types
  endpoint_private_access    = var.endpoint_private_access
  endpoint_public_access     = var.endpoint_public_access
  public_access_cidrs        = var.bastion_vm_ip != "" ? concat([var.bastion_vm_ip], var.github_actions_cidrs) : var.github_actions_cidrs
  cluster_creator_user       = var.cluster_creator_user
  bastion_vm_role_name       = var.bastion_vm_role_name
  tags                       = local.common_tags
  depends_on = [
    module.vpc,
    module.iam_roles_basic
  ]
}

