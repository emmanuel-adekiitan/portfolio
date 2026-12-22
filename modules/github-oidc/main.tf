# GitHub OIDC Provider (skip creating if already present in the AWS account)
data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

# --- Trust Policies ---
# Infra role: scoped to main branch and production environment (no unauthenticated PR write/apply)
data "aws_iam_policy_document" "github_oidc_infra_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        "repo:${var.github_org}/${var.github_repo}:ref:refs/heads/main",
        "repo:${var.github_org}/${var.github_repo}:environment:production",
        "repo:${var.github_org}@*/${var.github_repo}@*:ref:refs/heads/main",
        "repo:${var.github_org}@*/${var.github_repo}@*:environment:production"
      ]
    }
  }
}

# Site role: scoped to main branch and production environment
data "aws_iam_policy_document" "github_oidc_site_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        "repo:${var.github_org}/${var.github_repo}:ref:refs/heads/main",
        "repo:${var.github_org}/${var.github_repo}:environment:production",
        "repo:${var.github_org}@*/${var.github_repo}@*:ref:refs/heads/main",
        "repo:${var.github_org}@*/${var.github_repo}@*:environment:production"
      ]
    }
  }
}

# --- Role 1: Terraform Infra Role (State + OIDC/IAM reads + S3/CloudFront/OAC management) ---

resource "aws_iam_role" "github_deploy_infra" {
  name               = "github-oidc-portfolio-infra"
  assume_role_policy = data.aws_iam_policy_document.github_oidc_infra_trust.json
}

data "aws_iam_policy_document" "github_deploy_infra_permissions" {
  # Remote Terraform state bucket & native S3 lockfile objects
  statement {
    sid    = "TerraformStateBucket"
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]
    resources = ["arn:aws:s3:::${var.tfstate_bucket_name}"]
  }

  statement {
    sid    = "TerraformStateObjects"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]
    resources = ["arn:aws:s3:::${var.tfstate_bucket_name}/*"]
  }

  # Read-only OIDC provider refresh for data.aws_iam_openid_connect_provider.github
  statement {
    sid    = "GitHubOidcProviderReads"
    effect = "Allow"
    actions = [
      "iam:ListOpenIDConnectProviders",
      "iam:GetOpenIDConnectProvider"
    ]
    resources = ["*"]
  }

  # Read-only IAM role/policy refresh for the two GitHub OIDC roles
  statement {
    sid    = "PortfolioOidcRoleReads"
    effect = "Allow"
    actions = [
      "iam:GetRole",
      "iam:ListRolePolicies",
      "iam:GetRolePolicy",
      "iam:ListAttachedRolePolicies"
    ]
    resources = [
      aws_iam_role.github_deploy_infra.arn,
      aws_iam_role.github_deploy_site.arn
    ]
  }

  # Portfolio S3 bucket management + refresh sub-resource reads
  statement {
    sid    = "PortfolioBucketAdmin"
    effect = "Allow"
    actions = [
      "s3:CreateBucket",
      "s3:DeleteBucket",
      "s3:ListBucket",
      "s3:GetBucketAcl",
      "s3:GetBucketPolicy",
      "s3:PutBucketPolicy",
      "s3:GetBucketPublicAccessBlock",
      "s3:PutBucketPublicAccessBlock",
      "s3:GetBucketEncryption",
      "s3:GetEncryptionConfiguration",
      "s3:PutBucketEncryption",
      "s3:GetBucketVersioning",
      "s3:PutBucketVersioning",
      "s3:GetBucketOwnershipControls",
      "s3:PutBucketOwnershipControls",
      "s3:GetBucketCORS",
      "s3:GetBucketWebsite",
      "s3:GetAccelerateConfiguration",
      "s3:GetBucketRequestPayment",
      "s3:GetBucketLogging",
      "s3:GetLifecycleConfiguration",
      "s3:GetReplicationConfiguration",
      "s3:GetBucketObjectLockConfiguration",
      "s3:GetBucketTagging",
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]
    resources = [
      "arn:aws:s3:::${var.portfolio_bucket_name}",
      "arn:aws:s3:::${var.portfolio_bucket_name}/*"
    ]
  }

  # CloudFront OAC, Response Headers Policy, and Distribution management
  statement {
    sid    = "CloudFrontPortfolioScoped"
    effect = "Allow"
    actions = [
      "cloudfront:CreateDistribution",
      "cloudfront:UpdateDistribution",
      "cloudfront:DeleteDistribution",
      "cloudfront:GetDistribution",
      "cloudfront:GetDistributionConfig",
      "cloudfront:TagResource",
      "cloudfront:UntagResource",
      "cloudfront:ListTagsForResource",
      "cloudfront:CreateOriginAccessControl",
      "cloudfront:UpdateOriginAccessControl",
      "cloudfront:DeleteOriginAccessControl",
      "cloudfront:GetOriginAccessControl",
      "cloudfront:CreateResponseHeadersPolicy",
      "cloudfront:UpdateResponseHeadersPolicy",
      "cloudfront:DeleteResponseHeadersPolicy",
      "cloudfront:GetResponseHeadersPolicy"
    ]
    resources = ["*"] # CloudFront APIs do not support resource-level ARN scoping for all actions; gate with approval
  }
}

resource "aws_iam_role_policy" "github_deploy_infra" {
  name   = "portfolio-infra-least-privilege"
  role   = aws_iam_role.github_deploy_infra.id
  policy = data.aws_iam_policy_document.github_deploy_infra_permissions.json
}

# --- Role 2: Site Deploy Role (S3 sync + CloudFront invalidation only) ---

resource "aws_iam_role" "github_deploy_site" {
  name               = "github-oidc-portfolio-site"
  assume_role_policy = data.aws_iam_policy_document.github_oidc_site_trust.json
}

data "aws_iam_policy_document" "github_deploy_site_permissions" {
  statement {
    sid    = "SyncPortfolioBucketList"
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]
    resources = ["arn:aws:s3:::${var.portfolio_bucket_name}"]
  }

  statement {
    sid    = "SyncPortfolioObjects"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]
    resources = ["arn:aws:s3:::${var.portfolio_bucket_name}/*"]
  }

  statement {
    sid       = "InvalidatePortfolioCDN"
    effect    = "Allow"
    actions   = ["cloudfront:CreateInvalidation", "cloudfront:GetInvalidation"]
    resources = [var.cloudfront_distribution_arn]
  }
}

resource "aws_iam_role_policy" "github_deploy_site" {
  name   = "portfolio-site-least-privilege"
  role   = aws_iam_role.github_deploy_site.id
  policy = data.aws_iam_policy_document.github_deploy_site_permissions.json
}