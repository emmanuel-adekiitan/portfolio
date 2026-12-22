# Emmanuel Adekiitan — Cloud Infrastructure & DevOps Portfolio

![AWS Architecture](docs/architecture.png)

A dark-mode, static DevOps/SRE portfolio hosted on **AWS S3 + CloudFront Origin Access Control (OAC)** using modular **Terraform**, keyless **GitHub Actions OIDC**, and least-privilege IAM.

**Live Site:** [https://d2z7q1vmslchev.cloudfront.net](https://d2z7q1vmslchev.cloudfront.net)

---

## Architecture Overview

```text
Developer ──[git push]──▶ GitHub (emmanuel-adekiitan/portfolio)
                               │
                     GitHub Actions CI/CD
                  (Keyless AWS OIDC Federation)
                               │
            ┌──────────────────┴──────────────────┐
            ▼                                     ▼
   Infra Workflow                         Site Deploy Workflow
  (deploy-infra.yml)                       (sync + invalidate)
  • Security & Lint (Gitleaks)             • Private S3 Origin
  • Terraform Plan / Apply                   (Block Public Access)
                                                  │
                                         [OAC / SigV4 Signed]
                                                  ▼
                                      Amazon CloudFront CDN
                                      • Global Edge Caching
                                      • ACM TLS / HTTPS
                                                  │
                                                  ▼
                                           Global End Users