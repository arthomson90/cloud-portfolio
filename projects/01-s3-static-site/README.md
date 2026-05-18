# 01 — S3 Static Site + CloudFront

A static website deployed on AWS using Infrastructure as Code (Terraform). Production-pattern static hosting: S3 bucket + CloudFront CDN + HTTPS by default + global edge caching.

**Live URL:** [d2hl5us7bzhsbj.cloudfront.net](https://d2hl5us7bzhsbj.cloudfront.net) (torn down after exercise — re-runnable with `terraform apply`)

![Screenshot of the deployed page](screenshot.png)

---

## Architecture

```
[User Browser]
       |
       | HTTPS request
       v
[CloudFront Distribution]
   (CDN — 400+ global edge locations)
   • Auto SSL/HTTPS
   • Caches static content
   • Default root: index.html
       |
       | Origin fetch (cache miss only)
       v
[S3 Bucket — static website hosting mode]
   • Public read policy (s3:GetObject)
   • Indexed by index.html
   • Error page: error.html
       |
       v
   [index.html, error.html]
```

---

## What this deploys

Six AWS resources, all declared in Terraform:

| Resource | Purpose |
|---|---|
| `aws_s3_bucket` | Container for static files |
| `aws_s3_bucket_ownership_controls` | Allows ACL-aware ownership for compatibility |
| `aws_s3_bucket_public_access_block` | Explicit opt-OUT of "block all public access" |
| `aws_s3_bucket_website_configuration` | Enables S3's static website hosting mode |
| `aws_s3_bucket_policy` | JSON policy granting `s3:GetObject` to `Principal: *` |
| `aws_cloudfront_distribution` | CDN in front of S3 with HTTPS, edge caching, free SSL cert |

---

## Design decisions

### Pattern A (public bucket + CloudFront) — not Pattern B (OAC)

For simplicity, this deploy uses a **publicly readable S3 bucket** with CloudFront in front. Both the S3 website URL and the CloudFront URL serve content.

**In production**, the recommended pattern is Origin Access Control (OAC) — keep the S3 bucket private, give CloudFront a signed identity to fetch from it, force all traffic through CloudFront. This adds ~2 resources but improves security posture (no S3 URL exposed, all traffic gains CloudFront's WAF/Shield protection).

This is intentional scope reduction for a first deploy. Future iteration: migrate to OAC.

### `cache_policy_id` instead of `forwarded_values`

Used AWS-managed `CachingOptimized` cache policy (ID `658327ea-f89d-4fab-a63d-7e88639e58f6`) instead of the deprecated `forwarded_values` block. Modern best practice; eliminates the deprecation warning.

### Price class 100

Set `price_class = "PriceClass_100"` to limit CloudFront edge locations to US/Canada/Europe/Israel — cheapest tier, sufficient for a UK-focused project.

### No custom domain (this iteration)

Deployment uses the `*.cloudfront.net` URL CloudFront provides for free. A production version would add Route 53 + ACM cert (issued in `us-east-1` for CloudFront) + alias on the distribution. Skipped here to keep first-deploy scope manageable.

---

## Commands to reproduce

```
# Initialize Terraform (downloads AWS provider)
terraform init

# Preview what will be created
aws-vault exec alastair-admin -- terraform plan

# Apply (provisions resources in AWS — CloudFront takes ~10–15 min)
aws-vault exec alastair-admin -- terraform apply

# Upload the static content
aws-vault exec alastair-admin -- aws s3 cp index.html s3://<bucket-name>/index.html --content-type "text/html"
aws-vault exec alastair-admin -- aws s3 cp error.html s3://<bucket-name>/error.html --content-type "text/html"

# Tear down all resources when done
aws-vault exec alastair-admin -- terraform destroy
```

---

## File structure

```
01-s3-static-site/
├── README.md                  (this file)
├── terraform.tf               (Terraform + provider version constraints)
├── providers.tf               (AWS provider config — region eu-west-2)
├── variables.tf               (project_name, aws_region, environment)
├── main.tf                    (all 6 resources)
├── outputs.tf                 (bucket name, ARN, URLs, distribution ID)
├── index.html                 (the deployed page)
├── error.html                 (404 fallback)
└── screenshot.png             (deployed page running)
```

State is local (`terraform.tfstate`) — `.gitignored`. For production, state would live in S3+DynamoDB for team-shared locking.

---

## What I learned building this

- **The four-stroke Terraform engine** (`init → plan → apply → destroy`). The `plan` output is your safety net — read every line before approving an apply.
- **AWS made S3 strict by default** in 2023 — public buckets now require 5 resources (vs the 2 you'd see in older tutorials) due to ownership controls + public access blocks added to prevent data leaks.
- **CloudFront propagation takes ~10–15 minutes** even for small distributions — config has to land at 400+ edge locations.
- **IAM policy JSON is universal** across AWS services — the `Version / Effect / Principal / Action / Resource` structure I wrote for the bucket policy is identical to what you'd write for an IAM user policy.
- **`aws-vault` keeps long-lived credentials off disk** — credentials live in macOS Keychain, get injected as env vars at command time, never touch a plaintext file.

---

## Stack

- **Terraform v1.15.3** (HashiCorp)
- **AWS Provider v5.100.0** (hashicorp/aws)
- **Region:** eu-west-2 (London)
- **CDN:** CloudFront (`PriceClass_100`)
- **Auth:** aws-vault (macOS Keychain) + IAM user (MFA enforced)

---

*Built as part of the 2026 cloud sprint. Project #01 — first Terraform deploy.*
