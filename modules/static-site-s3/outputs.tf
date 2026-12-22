output "bucket_id" {
  value = aws_s3_bucket.portfolio.id
}

output "bucket_arn" {
  value = aws_s3_bucket.portfolio.arn
}

output "bucket_regional_domain_name" {
  value = aws_s3_bucket.portfolio.bucket_regional_domain_name
}