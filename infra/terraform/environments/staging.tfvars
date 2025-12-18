# ============================================================================
# Staging Environment Configuration
# ============================================================================
# Project: tic-tac-toe
# Environment: staging
# ============================================================================

# ------------------------------------------------------------------------------
# Core Settings
# ------------------------------------------------------------------------------

project_name = "tic-tac-toe"
environment  = "staging"
aws_region   = "us-east-1"

# ------------------------------------------------------------------------------
# S3 Configuration
# ------------------------------------------------------------------------------

# Allow bucket deletion for easier cleanup in staging
s3_force_destroy      = true
s3_versioning_enabled = true

# ------------------------------------------------------------------------------
# CloudFront Configuration
# ------------------------------------------------------------------------------

# Use cheapest price class for staging (US, Canada, Europe only)
cloudfront_price_class = "PriceClass_100"

# Shorter TTLs for staging to see changes faster
cloudfront_min_ttl     = 0
cloudfront_default_ttl = 300  # 5 minutes
cloudfront_max_ttl     = 3600 # 1 hour
cloudfront_compress    = true

# ------------------------------------------------------------------------------
# Custom Domain (Optional)
# ------------------------------------------------------------------------------
# Uncomment and configure if you have a staging domain

# domain_name         = "staging.tic-tac-toe.example.com"
# acm_certificate_arn = "arn:aws:acm:us-east-1:ACCOUNT_ID:certificate/CERT_ID"

# ------------------------------------------------------------------------------
# Additional Tags
# ------------------------------------------------------------------------------

additional_tags = {
  CostCenter = "development"
  Team       = "platform"
}
