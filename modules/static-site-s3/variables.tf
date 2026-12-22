variable "bucket_name" {
  description = "Globally unique name for the S3 bucket"
  type        = string
}

variable "cloudfront_distribution_arn" {
  description = "ARN of the CloudFront distribution permitted to read objects via OAC"
  type        = string
}

variable "kms_key_arn" {
  type        = string
  default     = null
  description = "Optional KMS key ARN for SSE-KMS; leave null to use SSE-S3 (AES256)."
}

variable "access_log_bucket" {
  type        = string
  default     = null
  description = "Optional target S3 bucket for server access logs."
}

variable "access_log_prefix" {
  type        = string
  default     = "s3-access-logs/"
  description = "Prefix for S3 server access logs."
}