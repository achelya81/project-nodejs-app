output "bucket_id" {
  description = "The name of the bucket"
  value       = aws_s3_bucket.alexander.id
}

output "bucket_arn" {
  description = "The ARN of the bucket"
  value       = aws_s3_bucket.alexander.arn
}

output "bucket_region" {
  description = "The AWS region this bucket resides in"
  value       = aws_s3_bucket.alexander.region
}
