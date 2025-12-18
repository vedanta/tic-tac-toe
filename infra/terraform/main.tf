# ============================================================================
# Main Terraform Configuration
# ============================================================================
# Project: tic-tac-toe
# Infrastructure: AWS S3 + CloudFront for Static React SPA
# ============================================================================
#
# Architecture:
#   User -> CloudFront (CDN) -> S3 (Static Files)
#
# Key Features:
#   - S3 bucket for static file storage (private, accessed via CloudFront OAI)
#   - CloudFront distribution for global CDN and HTTPS
#   - Origin Access Identity (OAI) for secure S3 access
#   - SPA routing support (404 -> index.html)
#   - Automatic gzip/brotli compression
#   - Optional custom domain support
#
# ============================================================================

# ------------------------------------------------------------------------------
# Terraform Backend Configuration
# ------------------------------------------------------------------------------
# Uncomment and configure for remote state management in production
#
# terraform {
#   backend "s3" {
#     bucket         = "your-terraform-state-bucket"
#     key            = "tic-tac-toe/${var.environment}/terraform.tfstate"
#     region         = "us-east-1"
#     encrypt        = true
#     dynamodb_table = "terraform-locks"
#   }
# }

# ------------------------------------------------------------------------------
# Local Variables
# ------------------------------------------------------------------------------

locals {
  # Resource naming convention: project-environment
  name_prefix = "${var.project_name}-${var.environment}"

  # Common tags applied to all resources
  common_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
    },
    var.additional_tags
  )
}

# ------------------------------------------------------------------------------
# S3 Website Module
# ------------------------------------------------------------------------------
# Creates an S3 bucket configured for static website hosting.
# The bucket is private - all public access goes through CloudFront.

module "s3_website" {
  source = "./modules/s3-website"

  bucket_name        = local.name_prefix
  force_destroy      = var.s3_force_destroy
  versioning_enabled = var.s3_versioning_enabled

  tags = local.common_tags
}

# ------------------------------------------------------------------------------
# CloudFront Distribution Module
# ------------------------------------------------------------------------------
# Creates a CloudFront distribution that serves content from the S3 bucket.
# Includes:
#   - Origin Access Identity for secure S3 access
#   - HTTPS enforcement
#   - SPA routing (custom error response for 404 -> index.html)
#   - Compression enabled
#   - Optional custom domain support

module "cloudfront" {
  source = "./modules/cloudfront"

  name_prefix                    = local.name_prefix
  s3_bucket_id                   = module.s3_website.bucket_id
  s3_bucket_arn                  = module.s3_website.bucket_arn
  s3_bucket_regional_domain_name = module.s3_website.bucket_regional_domain_name

  # CloudFront configuration
  price_class = var.cloudfront_price_class
  min_ttl     = var.cloudfront_min_ttl
  default_ttl = var.cloudfront_default_ttl
  max_ttl     = var.cloudfront_max_ttl
  compress    = var.cloudfront_compress

  # Optional custom domain
  domain_name         = var.domain_name
  acm_certificate_arn = var.acm_certificate_arn

  tags = local.common_tags
}
