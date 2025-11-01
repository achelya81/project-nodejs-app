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


module "vpc" {
  source = "../../modules/vpc"

  vpc_name              = var.vpc_name
  vpc_cidr              = var.vpc_cidr
  availability_zones    = local.availability_zones
  public_subnet_cidrs   = local.public_subnet_cidrs
  private_subnet_cidrs  = local.private_subnet_cidrs
  enable_nat_gateway    = var.enable_nat_gateway
  enable_dns_hostnames  = var.enable_dns_hostnames
  enable_dns_support    = var.enable_dns_support
  cluster_name          = var.cluster_name
  allowed_ingress_ports = var.ingress_ports

  tags = local.vpc_tags
}

module "iam_roles" {
  source = "../../modules/iam_roles"

  cluster_name = var.cluster_name
  tags         = local.common_tags
}
