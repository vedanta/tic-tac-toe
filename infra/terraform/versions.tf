# ============================================================================
# Terraform Version Constraints
# ============================================================================
# Project: tic-tac-toe
# Infrastructure: AWS S3 + CloudFront (Static Website Hosting)
# ============================================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
