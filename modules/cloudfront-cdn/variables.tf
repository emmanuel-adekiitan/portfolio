variable "name_prefix" {
  description = "Prefix used to name OAC and CloudFront resources"
  type        = string
}

variable "bucket_id" {
  description = "S3 bucket ID"
  type        = string
}

variable "bucket_regional_domain" {
  description = "S3 bucket regional domain name (not website endpoint)"
  type        = string
}

variable "price_class" {
  description = "CloudFront price class"
  type        = string
}

variable "custom_domain_name" {
  description = "Optional custom domain name"
  type        = string
  default     = ""
}

variable "acm_certificate_arn" {
  description = "Optional ACM certificate ARN in us-east-1"
  type        = string
  default     = ""
}