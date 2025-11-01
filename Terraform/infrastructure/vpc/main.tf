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
