# ============================================================================
# Production Environment Configuration
# ============================================================================
# Project: tic-tac-toe
# Environment: production
# ============================================================================

# ------------------------------------------------------------------------------
# Core Settings
# ------------------------------------------------------------------------------

project_name = "tic-tac-toe"
environment  = "production"
aws_region   = "us-east-1"

# ------------------------------------------------------------------------------
# S3 Configuration
# ------------------------------------------------------------------------------

# Prevent accidental bucket deletion in production
s3_force_destroy      = false
s3_versioning_enabled = true

# ------------------------------------------------------------------------------
# CloudFront Configuration
# ------------------------------------------------------------------------------

# Use all edge locations for best global performance in production
cloudfront_price_class = "PriceClass_All"

# Longer TTLs for production (better caching, lower costs)
cloudfront_min_ttl     = 0
cloudfront_default_ttl = 86400  # 24 hours
cloudfront_max_ttl     = 604800 # 7 days
cloudfront_compress    = true

# ------------------------------------------------------------------------------
# Custom Domain (Optional)
# ------------------------------------------------------------------------------
# Uncomment and configure for production domain

# domain_name         = "tic-tac-toe.example.com"
# acm_certificate_arn = "arn:aws:acm:us-east-1:ACCOUNT_ID:certificate/CERT_ID"

# ------------------------------------------------------------------------------
# Additional Tags
# ------------------------------------------------------------------------------

additional_tags = {
  CostCenter  = "production"
  Team        = "platform"
  Criticality = "low"
}
