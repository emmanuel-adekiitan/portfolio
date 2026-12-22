variable "bucket_name" {
  description = "Globally unique name for the S3 bucket"
  type        = string
}

variable "cloudfront_distribution_arn" {
  description = "ARN of the CloudFront distribution permitted to read objects via OAC"
  type        = string
}