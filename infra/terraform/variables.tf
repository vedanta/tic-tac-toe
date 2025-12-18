# ============================================================================
# Input Variables
# ============================================================================
# Project: tic-tac-toe
# ============================================================================

# ------------------------------------------------------------------------------
# Required Variables
# ------------------------------------------------------------------------------

variable "project_name" {
  description = "Name of the project (used for resource naming)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "Project name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "environment" {
  description = "Deployment environment (staging, production)"
  type        = string

  validation {
    condition     = contains(["development", "staging", "production"], var.environment)
    error_message = "Environment must be one of: development, staging, production."
  }
}

# ------------------------------------------------------------------------------
# AWS Configuration
# ------------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region for resource deployment"
  type        = string
  default     = "us-east-1"
}

# ------------------------------------------------------------------------------
# S3 Configuration
# ------------------------------------------------------------------------------

variable "s3_force_destroy" {
  description = "Allow bucket deletion even when not empty (use with caution in production)"
  type        = bool
  default     = false
}

variable "s3_versioning_enabled" {
  description = "Enable versioning for the S3 bucket"
  type        = bool
  default     = true
}

# ------------------------------------------------------------------------------
# CloudFront Configuration
# ------------------------------------------------------------------------------

variable "cloudfront_price_class" {
  description = "CloudFront price class (affects edge location coverage and cost)"
  type        = string
  default     = "PriceClass_100" # US, Canada, Europe only (lowest cost)

  validation {
    condition = contains([
      "PriceClass_100", # US, Canada, Europe
      "PriceClass_200", # US, Canada, Europe, Asia, Middle East, Africa
      "PriceClass_All"  # All edge locations (highest cost)
    ], var.cloudfront_price_class)
    error_message = "Price class must be one of: PriceClass_100, PriceClass_200, PriceClass_All."
  }
}

variable "cloudfront_min_ttl" {
  description = "Minimum TTL for cached objects (seconds)"
  type        = number
  default     = 0
}

variable "cloudfront_default_ttl" {
  description = "Default TTL for cached objects (seconds)"
  type        = number
  default     = 3600 # 1 hour
}

variable "cloudfront_max_ttl" {
  description = "Maximum TTL for cached objects (seconds)"
  type        = number
  default     = 86400 # 24 hours
}

variable "cloudfront_compress" {
  description = "Enable automatic compression (gzip/brotli) for CloudFront"
  type        = bool
  default     = true
}

# ------------------------------------------------------------------------------
# Custom Domain (Optional)
# ------------------------------------------------------------------------------

variable "domain_name" {
  description = "Custom domain name for the website (optional)"
  type        = string
  default     = ""
}

variable "acm_certificate_arn" {
  description = "ARN of ACM certificate for custom domain (required if domain_name is set)"
  type        = string
  default     = ""
}

# ------------------------------------------------------------------------------
# Tags
# ------------------------------------------------------------------------------

variable "additional_tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}
