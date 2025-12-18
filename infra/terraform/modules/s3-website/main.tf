# ============================================================================
# S3 Website Module
# ============================================================================
# Creates an S3 bucket optimized for static website hosting via CloudFront.
# The bucket itself is private - all public access is through CloudFront OAI.
# ============================================================================

# ------------------------------------------------------------------------------
# S3 Bucket
# ------------------------------------------------------------------------------

resource "aws_s3_bucket" "website" {
  bucket = var.bucket_name

  # Allow deletion of non-empty bucket in development/staging
  force_destroy = var.force_destroy

  tags = merge(var.tags, {
    Name = var.bucket_name
  })
}

# ------------------------------------------------------------------------------
# Bucket Versioning
# ------------------------------------------------------------------------------
# Enables versioning for rollback capability and accidental deletion protection

resource "aws_s3_bucket_versioning" "website" {
  bucket = aws_s3_bucket.website.id

  versioning_configuration {
    status = var.versioning_enabled ? "Enabled" : "Disabled"
  }
}

# ------------------------------------------------------------------------------
# Block Public Access
# ------------------------------------------------------------------------------
# All public access is blocked - CloudFront OAI is the only access path

resource "aws_s3_bucket_public_access_block" "website" {
  bucket = aws_s3_bucket.website.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ------------------------------------------------------------------------------
# Bucket Ownership Controls
# ------------------------------------------------------------------------------

resource "aws_s3_bucket_ownership_controls" "website" {
  bucket = aws_s3_bucket.website.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# ------------------------------------------------------------------------------
# Server-Side Encryption
# ------------------------------------------------------------------------------
# Enable default encryption for all objects

resource "aws_s3_bucket_server_side_encryption_configuration" "website" {
  bucket = aws_s3_bucket.website.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

# ------------------------------------------------------------------------------
# CORS Configuration
# ------------------------------------------------------------------------------
# Allow web fonts and other assets to be loaded from the bucket

resource "aws_s3_bucket_cors_configuration" "website" {
  bucket = aws_s3_bucket.website.id

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["GET", "HEAD"]
    allowed_origins = ["*"]
    expose_headers  = ["ETag"]
    max_age_seconds = 3600
  }
}

# ------------------------------------------------------------------------------
# Lifecycle Rules
# ------------------------------------------------------------------------------
# Clean up old versions and incomplete uploads

resource "aws_s3_bucket_lifecycle_configuration" "website" {
  bucket = aws_s3_bucket.website.id

  # Only apply lifecycle rules if versioning is enabled
  dynamic "rule" {
    for_each = var.versioning_enabled ? [1] : []
    content {
      id     = "cleanup-old-versions"
      status = "Enabled"

      # Clean up non-current versions after 30 days
      noncurrent_version_expiration {
        noncurrent_days = 30
      }
    }
  }

  rule {
    id     = "abort-incomplete-uploads"
    status = "Enabled"

    # Abort incomplete multipart uploads after 7 days
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}
