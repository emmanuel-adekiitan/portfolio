provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "emmanuel-adekiitan-portfolio"
      ManagedBy   = "Terraform"
      Owner       = "Emmanuel Adekiitan"
      Environment = var.environment
    }
  }
}