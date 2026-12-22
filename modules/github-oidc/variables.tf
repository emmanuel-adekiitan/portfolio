variable "github_org" {
  type        = string
  description = "GitHub organization or username (e.g., emmanuel-adekiitan)"
}

variable "github_repo" {
  type        = string
  description = "GitHub repository name"
}

variable "tfstate_bucket_name" {
  type        = string
  description = "S3 bucket name storing Terraform remote state and native lockfiles"
  default     = "opemma-tfstate-prod-2026"
}

variable "portfolio_bucket_name" {
  type        = string
  description = "S3 bucket name hosting the portfolio site assets"
  default     = "opemma-portfolio-prod-2026"
}

variable "cloudfront_distribution_arn" {
  type        = string
  description = "ARN of the portfolio CloudFront distribution"
}