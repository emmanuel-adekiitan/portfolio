output "s3_bucket_name" {
  description = "Private S3 bucket name for uploading site artifacts"
  value       = module.site_bucket.bucket_id
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID for cache invalidations"
  value       = module.cdn.distribution_id
}

output "cloudfront_domain_name" {
  description = "Default CloudFront distribution domain name"
  value       = module.cdn.distribution_domain_name
}

output "portfolio_url" {
  description = "Primary HTTPS URL for the live portfolio"
  value       = var.custom_domain_name != "" ? "https://${var.custom_domain_name}" : "https://${module.cdn.distribution_domain_name}"
}

output "github_infra_role_arn" {
  description = "IAM role ARN for GitHub Actions Terraform infra deployments"
  value       = module.github_oidc.github_infra_role_arn
}

output "github_site_role_arn" {
  description = "IAM role ARN for GitHub Actions static site deployments"
  value       = module.github_oidc.github_site_role_arn
}