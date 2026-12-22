module "site_bucket" {
  source = "./modules/static-site-s3"

  bucket_name                 = var.bucket_name
  cloudfront_distribution_arn = module.cdn.distribution_arn
}

module "cdn" {
  source = "./modules/cloudfront-cdn"

  name_prefix            = var.bucket_name
  bucket_id              = module.site_bucket.bucket_id
  bucket_regional_domain = module.site_bucket.bucket_regional_domain_name
  price_class            = var.price_class
  custom_domain_name     = var.custom_domain_name
  acm_certificate_arn    = var.acm_certificate_arn
}

module "github_oidc" {
  source = "./modules/github-oidc"

  github_org                  = var.github_org
  github_repo                 = var.github_repo
  tfstate_bucket_name         = var.tfstate_bucket_name
  portfolio_bucket_name       = var.bucket_name
  cloudfront_distribution_arn = module.cdn.distribution_arn
}