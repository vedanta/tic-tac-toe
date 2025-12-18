# ============================================================================
# Terraform Outputs
# ============================================================================
# Project: tic-tac-toe
# ============================================================================

# ------------------------------------------------------------------------------
# S3 Outputs
# ------------------------------------------------------------------------------

output "s3_bucket_name" {
  description = "Name of the S3 bucket hosting the static website"
  value       = module.s3_website.bucket_name
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = module.s3_website.bucket_arn
}

output "s3_bucket_regional_domain_name" {
  description = "Regional domain name of the S3 bucket"
  value       = module.s3_website.bucket_regional_domain_name
}

# ------------------------------------------------------------------------------
# CloudFront Outputs
# ------------------------------------------------------------------------------

output "cloudfront_distribution_id" {
  description = "ID of the CloudFront distribution"
  value       = module.cloudfront.distribution_id
}

output "cloudfront_distribution_arn" {
  description = "ARN of the CloudFront distribution"
  value       = module.cloudfront.distribution_arn
}

output "cloudfront_domain_name" {
  description = "Domain name of the CloudFront distribution"
  value       = module.cloudfront.distribution_domain_name
}

output "cloudfront_hosted_zone_id" {
  description = "Hosted zone ID for the CloudFront distribution (for Route53 alias records)"
  value       = module.cloudfront.distribution_hosted_zone_id
}

# ------------------------------------------------------------------------------
# Website URLs
# ------------------------------------------------------------------------------

output "website_url" {
  description = "Primary URL for accessing the website"
  value       = "https://${module.cloudfront.distribution_domain_name}"
}

output "custom_domain_url" {
  description = "Custom domain URL (if configured)"
  value       = var.domain_name != "" ? "https://${var.domain_name}" : null
}

# ------------------------------------------------------------------------------
# Deployment Information
# ------------------------------------------------------------------------------

output "deployment_info" {
  description = "Summary of deployment information"
  value = {
    environment     = var.environment
    region          = var.aws_region
    bucket_name     = module.s3_website.bucket_name
    distribution_id = module.cloudfront.distribution_id
    website_url     = "https://${module.cloudfront.distribution_domain_name}"
    custom_domain   = var.domain_name != "" ? var.domain_name : "not configured"
  }
}

# ------------------------------------------------------------------------------
# Deployment Commands (for reference)
# ------------------------------------------------------------------------------

output "deploy_commands" {
  description = "Commands to deploy the static website"
  value = {
    build_command      = "cd ../../ && npm run build"
    sync_command       = "aws s3 sync ../../dist s3://${module.s3_website.bucket_name} --delete"
    invalidate_command = "aws cloudfront create-invalidation --distribution-id ${module.cloudfront.distribution_id} --paths '/*'"
  }
}
