# ============================================================================
# CloudFront Module
# ============================================================================
# Creates a CloudFront distribution for serving a React SPA from S3.
#
# Features:
#   - Origin Access Control (OAC) for secure S3 access
#   - HTTPS enforcement
#   - SPA routing support (custom error responses)
#   - Automatic compression (gzip/brotli)
#   - Optional custom domain support
# ============================================================================

# ------------------------------------------------------------------------------
# Origin Access Control (OAC)
# ------------------------------------------------------------------------------
# Replaces legacy Origin Access Identity (OAI)
# Provides secure access from CloudFront to S3

resource "aws_cloudfront_origin_access_control" "website" {
  name                              = "${var.name_prefix}-oac"
  description                       = "OAC for ${var.name_prefix} S3 bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# ------------------------------------------------------------------------------
# S3 Bucket Policy
# ------------------------------------------------------------------------------
# Allow CloudFront to access the S3 bucket via OAC

resource "aws_s3_bucket_policy" "website" {
  bucket = var.s3_bucket_id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipal"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${var.s3_bucket_arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.website.arn
          }
        }
      }
    ]
  })
}

# ------------------------------------------------------------------------------
# Cache Policy
# ------------------------------------------------------------------------------
# Custom cache policy optimized for static assets

resource "aws_cloudfront_cache_policy" "website" {
  name        = "${var.name_prefix}-cache-policy"
  comment     = "Cache policy for ${var.name_prefix} static website"
  min_ttl     = var.min_ttl
  default_ttl = var.default_ttl
  max_ttl     = var.max_ttl

  parameters_in_cache_key_and_forwarded_to_origin {
    cookies_config {
      cookie_behavior = "none"
    }

    headers_config {
      header_behavior = "none"
    }

    query_strings_config {
      query_string_behavior = "none"
    }

    enable_accept_encoding_brotli = var.compress
    enable_accept_encoding_gzip   = var.compress
  }
}

# ------------------------------------------------------------------------------
# Response Headers Policy
# ------------------------------------------------------------------------------
# Security headers for best practices

resource "aws_cloudfront_response_headers_policy" "security" {
  name    = "${var.name_prefix}-security-headers"
  comment = "Security headers for ${var.name_prefix}"

  security_headers_config {
    # Prevent clickjacking
    frame_options {
      frame_option = "DENY"
      override     = true
    }

    # Prevent MIME type sniffing
    content_type_options {
      override = true
    }

    # Enable XSS protection (legacy browsers)
    xss_protection {
      mode_block = true
      protection = true
      override   = true
    }

    # Enforce HTTPS
    strict_transport_security {
      access_control_max_age_sec = 31536000 # 1 year
      include_subdomains         = true
      preload                    = true
      override                   = true
    }

    # Referrer policy
    referrer_policy {
      referrer_policy = "strict-origin-when-cross-origin"
      override        = true
    }

    # Content Security Policy
    content_security_policy {
      content_security_policy = "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; font-src 'self' data:; connect-src 'self';"
      override                = true
    }
  }
}

# ------------------------------------------------------------------------------
# CloudFront Distribution
# ------------------------------------------------------------------------------

resource "aws_cloudfront_distribution" "website" {
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "${var.name_prefix} static website"
  default_root_object = "index.html"
  price_class         = var.price_class
  http_version        = "http2and3"

  # Custom domain aliases (if configured)
  aliases = var.domain_name != "" ? [var.domain_name] : []

  # S3 Origin Configuration
  origin {
    domain_name              = var.s3_bucket_regional_domain_name
    origin_id                = "S3-${var.s3_bucket_id}"
    origin_access_control_id = aws_cloudfront_origin_access_control.website.id
  }

  # Default Cache Behavior
  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-${var.s3_bucket_id}"

    # Use custom cache policy
    cache_policy_id            = aws_cloudfront_cache_policy.website.id
    response_headers_policy_id = aws_cloudfront_response_headers_policy.security.id

    # Enforce HTTPS
    viewer_protocol_policy = "redirect-to-https"

    compress = var.compress
  }

  # SPA Routing Support
  # React Router uses client-side routing, so 404s should return index.html
  custom_error_response {
    error_code            = 403
    response_code         = 200
    response_page_path    = "/index.html"
    error_caching_min_ttl = 10
  }

  custom_error_response {
    error_code            = 404
    response_code         = 200
    response_page_path    = "/index.html"
    error_caching_min_ttl = 10
  }

  # SSL/TLS Configuration
  viewer_certificate {
    # Use custom certificate if domain is configured
    acm_certificate_arn = var.acm_certificate_arn != "" ? var.acm_certificate_arn : null

    # Use CloudFront default certificate if no custom domain
    cloudfront_default_certificate = var.acm_certificate_arn == "" ? true : false

    # TLS configuration (only for custom certificates)
    ssl_support_method       = var.acm_certificate_arn != "" ? "sni-only" : null
    minimum_protocol_version = var.acm_certificate_arn != "" ? "TLSv1.2_2021" : null
  }

  # Geo-restriction (none - allow all)
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # Wait for distribution to deploy
  wait_for_deployment = true

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-cdn"
  })
}
