#!/bin/bash
# ============================================================================
# Deploy Script
# ============================================================================
# Project: tic-tac-toe
# Purpose: Deploy static files to S3 and invalidate CloudFront cache
# Usage: ./scripts/deploy.sh <environment>
# ============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
DIST_DIR="$PROJECT_ROOT/dist"
AWS_REGION="${AWS_REGION:-us-east-1}"

# Function to print colored output
print_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Function to display usage
usage() {
    echo "Usage: $0 <environment>"
    echo ""
    echo "Arguments:"
    echo "  environment    Target environment (staging|production)"
    echo ""
    echo "Environment variables:"
    echo "  S3_BUCKET_STAGING       S3 bucket for staging"
    echo "  S3_BUCKET_PRODUCTION    S3 bucket for production"
    echo "  CLOUDFRONT_STAGING_ID   CloudFront distribution ID for staging"
    echo "  CLOUDFRONT_PRODUCTION_ID CloudFront distribution ID for production"
    echo "  AWS_REGION              AWS region (default: us-east-1)"
    echo ""
    echo "Examples:"
    echo "  $0 staging"
    echo "  $0 production"
    exit 1
}

# Check required arguments
if [ -z "$1" ]; then
    print_error "Environment argument is required"
    usage
fi

ENVIRONMENT="$1"

# Validate environment
if [[ "$ENVIRONMENT" != "staging" && "$ENVIRONMENT" != "production" ]]; then
    print_error "Invalid environment: $ENVIRONMENT"
    print_error "Must be 'staging' or 'production'"
    exit 1
fi

# Set environment-specific variables
if [ "$ENVIRONMENT" == "staging" ]; then
    S3_BUCKET="${S3_BUCKET_STAGING}"
    CLOUDFRONT_ID="${CLOUDFRONT_STAGING_ID}"
else
    S3_BUCKET="${S3_BUCKET_PRODUCTION}"
    CLOUDFRONT_ID="${CLOUDFRONT_PRODUCTION_ID}"
fi

# Validate required environment variables
if [ -z "$S3_BUCKET" ]; then
    print_error "S3_BUCKET_${ENVIRONMENT^^} environment variable is not set"
    exit 1
fi

if [ -z "$CLOUDFRONT_ID" ]; then
    print_error "CLOUDFRONT_${ENVIRONMENT^^}_ID environment variable is not set"
    exit 1
fi

# Check if dist directory exists
if [ ! -d "$DIST_DIR" ]; then
    print_error "Build directory not found: $DIST_DIR"
    print_info "Run 'npm run build' first"
    exit 1
fi

# Check if dist directory has files
if [ -z "$(ls -A "$DIST_DIR")" ]; then
    print_error "Build directory is empty: $DIST_DIR"
    exit 1
fi

# Check AWS CLI
if ! command -v aws &> /dev/null; then
    print_error "AWS CLI is not installed"
    exit 1
fi

# Check AWS credentials
if ! aws sts get-caller-identity &> /dev/null; then
    print_error "AWS credentials are not configured or invalid"
    exit 1
fi

echo ""
echo "========================================"
echo "DEPLOYMENT TO ${ENVIRONMENT^^}"
echo "========================================"
echo "S3 Bucket: $S3_BUCKET"
echo "CloudFront ID: $CLOUDFRONT_ID"
echo "Region: $AWS_REGION"
echo "Source: $DIST_DIR"
echo "========================================"
echo ""

# Step 1: Sync static assets (with long cache)
print_info "Syncing static assets to S3..."
aws s3 sync "$DIST_DIR" "s3://$S3_BUCKET" \
    --delete \
    --cache-control "public, max-age=31536000, immutable" \
    --exclude "index.html" \
    --exclude "*.json" \
    --region "$AWS_REGION"
print_success "Static assets synced"

# Step 2: Upload index.html (no cache)
print_info "Uploading index.html with no-cache..."
aws s3 cp "$DIST_DIR/index.html" "s3://$S3_BUCKET/index.html" \
    --cache-control "no-cache, no-store, must-revalidate" \
    --region "$AWS_REGION"
print_success "index.html uploaded"

# Step 3: Upload JSON files (short cache)
print_info "Uploading JSON files..."
aws s3 sync "$DIST_DIR" "s3://$S3_BUCKET" \
    --exclude "*" \
    --include "*.json" \
    --cache-control "public, max-age=3600" \
    --region "$AWS_REGION"
print_success "JSON files uploaded"

# Step 4: Invalidate CloudFront cache
print_info "Creating CloudFront invalidation..."
INVALIDATION_OUTPUT=$(aws cloudfront create-invalidation \
    --distribution-id "$CLOUDFRONT_ID" \
    --paths "/*" \
    --region "$AWS_REGION" 2>&1)

INVALIDATION_ID=$(echo "$INVALIDATION_OUTPUT" | grep -o '"Id": "[^"]*"' | cut -d'"' -f4)

if [ -n "$INVALIDATION_ID" ]; then
    print_success "Invalidation created: $INVALIDATION_ID"

    print_info "Waiting for invalidation to complete..."
    aws cloudfront wait invalidation-completed \
        --distribution-id "$CLOUDFRONT_ID" \
        --id "$INVALIDATION_ID" \
        --region "$AWS_REGION"
    print_success "Invalidation completed"
else
    print_warning "Could not get invalidation ID, continuing..."
fi

echo ""
echo "========================================"
print_success "Deployment to ${ENVIRONMENT} complete!"
echo "========================================"
