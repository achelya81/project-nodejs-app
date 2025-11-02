variable "bucket_name" {
  description = "Name of the S3 bucket for Terraform backend state"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}
