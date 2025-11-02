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
  region = var.region
}

# S3 Bucket for Terraform Backend State
module "s3_backend" {
  source = "../modules/s3"

  bucket_name         = var.bucket_name
  enable_versioning   = true
  sse_algorithm       = "AES256"
  block_public_acls   = true
  block_public_policy = true
  ignore_public_acls  = true
  restrict_public_buckets = true

  tags = local.common_tags
}
