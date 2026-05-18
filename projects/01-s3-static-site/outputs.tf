output "bucket_name" {
  description = "Name of the S3 bucket created"
  value       = aws_s3_bucket.site.id
}

output "bucket_arn" {
  description = "ARN of the S3 bucket — referenced in policies"
  value       = aws_s3_bucket.site.arn
}

output "s3_website_url" {
  description = "Direct S3 website endpoint URL (HTTP only — use CloudFront URL for HTTPS)"
  value       = "http://${aws_s3_bucket_website_configuration.site.website_endpoint}"
}

output "cloudfront_url" {
  description = "CloudFront distribution URL — use this in your browser (HTTPS)"
  value       = "https://${aws_cloudfront_distribution.site.domain_name}"
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID — used for cache invalidations"
  value       = aws_cloudfront_distribution.site.id
}