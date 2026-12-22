terraform {
  backend "s3" {
    bucket       = "opemma-tfstate-prod-2026"
    key          = "portfolio/terraform.tfstate"
    region       = "ca-central-1"
    encrypt      = true
    use_lockfile = true
  }
}