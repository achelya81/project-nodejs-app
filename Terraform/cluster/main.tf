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


module "s3_bucket" {
  source = "../modules/s3_bucket"

  bucket_name         = var.bucket_name
  versioning_enabled  = var.s3_versioning_enabled
  sse_algorithm       = var.s3_sse_algorithm
  block_public_access = var.s3_block_public_access

  tags = local.s3_bucket_tags
}

module "vpc" {
  source = "../modules/vpc"

  vpc_name             = var.vpc_name
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  enable_nat_gateway   = var.enable_nat_gateway
  enable_dns_hostnames = var.enable_dns_hostnames
  enable_dns_support   = var.enable_dns_support
  cluster_name         = var.cluster_name

  tags = local.vpc_tags

  depends_on = [module.s3_bucket]
}

module "iam_roles" {
  source = "../modules/iam_roles"

  cluster_name = var.cluster_name
  tags         = local.common_tags

  depends_on = [module.s3_bucket]
}
