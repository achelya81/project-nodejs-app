output "bucket_id" {
  description = "The name of the bucket"
  value       = module.s3_backend.bucket_id
}

output "bucket_arn" {
  description = "The ARN of the bucket"
  value       = module.s3_backend.bucket_arn
}

output "bucket_region" {
  description = "The AWS region this bucket resides in"
  value       = module.s3_backend.bucket_region
}
