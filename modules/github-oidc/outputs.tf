output "github_infra_role_arn" {
  description = "IAM role ARN assumed by GitHub Actions OIDC for Terraform infrastructure runs"
  value       = aws_iam_role.github_deploy_infra.arn
}

output "github_site_role_arn" {
  description = "IAM role ARN assumed by GitHub Actions OIDC for S3 sync and CloudFront invalidations"
  value       = aws_iam_role.github_deploy_site.arn
}

output "oidc_provider_arn" {
  description = "ARN of the existing GitHub Actions OIDC identity provider"
  value       = data.aws_iam_openid_connect_provider.github.arn
}