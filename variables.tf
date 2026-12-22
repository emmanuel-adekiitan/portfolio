variable "aws_region" {
  description = "Primary AWS region for the private S3 origin bucket"
  type        = string
  default     = "ca-central-1"
}

variable "environment" {
  description = "Deployment environment name"
  type        = string
  default     = "prod"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name for portfolio static assets"
  type        = string
}

variable "price_class" {
  description = "CloudFront edge price class (PriceClass_100 is lowest cost for Free Tier)"
  type        = string
  default     = "PriceClass_100"

  validation {
    condition     = contains(["PriceClass_100", "PriceClass_200", "PriceClass_All"], var.price_class)
    error_message = "price_class must be one of PriceClass_100, PriceClass_200, or PriceClass_All."
  }
}

variable "custom_domain_name" {
  description = "Optional custom domain (e.g., opemma.dev). Leave empty to use *.cloudfront.net"
  type        = string
  default     = ""
}

variable "acm_certificate_arn" {
  description = "Optional ACM certificate ARN in us-east-1 when custom_domain_name is set"
  type        = string
  default     = ""
}

variable "github_org" {
  description = "GitHub organization or username"
  type        = string
}

variable "github_repo" {
  description = "GitHub repository name"
  type        = string
}

variable "tfstate_bucket_name" {
  description = "S3 bucket storing Terraform remote state"
  type        = string
  default     = "opemma-tfstate-prod-2026"
}