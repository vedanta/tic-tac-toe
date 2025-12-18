#!/bin/bash
# ============================================================================
# Production Deploy Script
# ============================================================================
# Project: tic-tac-toe
# Purpose: Deploy to production with additional safety checks
# Usage: ./scripts/deploy-production.sh [version]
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
    echo "Usage: $0 [version]"
    echo ""
    echo "Arguments:"
    echo "  version    Version being deployed (e.g., v1.0.0)"
    echo ""
    echo "Environment variables required:"
    echo "  S3_BUCKET_PRODUCTION       S3 bucket for production"
    echo "  CLOUDFRONT_PRODUCTION_ID   CloudFront distribution ID"
    echo ""
    echo "Example:"
    echo "  $0 v1.0.0"
    exit 1
}

VERSION="${1:-unknown}"

echo ""
echo "========================================"
echo "PRODUCTION DEPLOYMENT"
echo "========================================"
echo "Version: $VERSION"
echo "Time: $(date -u +"%Y-%m-%d %H:%M:%S UTC")"
echo "========================================"
echo ""

# Safety check: Require confirmation
print_warning "You are about to deploy to PRODUCTION!"
print_warning "This will affect live users."
echo ""
read -p "Type 'DEPLOY' to confirm: " CONFIRM

if [ "$CONFIRM" != "DEPLOY" ]; then
    print_error "Deployment cancelled"
    exit 1
fi

# Validate required environment variables
if [ -z "$S3_BUCKET_PRODUCTION" ]; then
    print_error "S3_BUCKET_PRODUCTION environment variable is not set"
    exit 1
fi

if [ -z "$CLOUDFRONT_PRODUCTION_ID" ]; then
    print_error "CLOUDFRONT_PRODUCTION_ID environment variable is not set"
    exit 1
fi

# Check if dist directory exists and has files
if [ ! -d "$DIST_DIR" ] || [ -z "$(ls -A "$DIST_DIR")" ]; then
    print_error "Build directory not found or empty: $DIST_DIR"
    print_info "Run 'npm run build' first"
    exit 1
fi

# Check AWS credentials
if ! aws sts get-caller-identity &> /dev/null; then
    print_error "AWS credentials are not configured or invalid"
    exit 1
fi

# Pre-deployment checks
print_info "Running pre-deployment checks..."

# Check 1: Verify index.html exists
if [ ! -f "$DIST_DIR/index.html" ]; then
    print_error "index.html not found in build directory"
    exit 1
fi
print_success "index.html exists"

# Check 2: Verify assets directory exists
if [ ! -d "$DIST_DIR/assets" ]; then
    print_warning "assets directory not found - this may be expected for simple builds"
fi

# Check 3: Current production state
print_info "Checking current production state..."
CURRENT_OBJECTS=$(aws s3 ls "s3://$S3_BUCKET_PRODUCTION" --summarize | grep "Total Objects" | awk '{print $3}')
print_info "Current objects in production: $CURRENT_OBJECTS"

# Create backup reference
BACKUP_TAG="pre-deploy-$(date +%Y%m%d-%H%M%S)"
print_info "Backup reference: $BACKUP_TAG"

echo ""
print_info "Starting production deployment..."
echo ""

# Step 1: Sync static assets
print_info "Syncing static assets to S3..."
aws s3 sync "$DIST_DIR" "s3://$S3_BUCKET_PRODUCTION" \
    --delete \
    --cache-control "public, max-age=31536000, immutable" \
    --exclude "index.html" \
    --exclude "*.json" \
    --region "$AWS_REGION"
print_success "Static assets synced"

# Step 2: Upload index.html with version metadata
print_info "Uploading index.html..."
aws s3 cp "$DIST_DIR/index.html" "s3://$S3_BUCKET_PRODUCTION/index.html" \
    --cache-control "no-cache, no-store, must-revalidate" \
    --metadata "version=$VERSION,deployed-at=$(date -u +%Y%m%dT%H%M%SZ)" \
    --region "$AWS_REGION"
print_success "index.html uploaded with version metadata"

# Step 3: Upload JSON files
print_info "Uploading JSON files..."
aws s3 sync "$DIST_DIR" "s3://$S3_BUCKET_PRODUCTION" \
    --exclude "*" \
    --include "*.json" \
    --cache-control "public, max-age=3600" \
    --region "$AWS_REGION"
print_success "JSON files uploaded"

# Step 4: Invalidate CloudFront
print_info "Creating CloudFront invalidation..."
INVALIDATION_OUTPUT=$(aws cloudfront create-invalidation \
    --distribution-id "$CLOUDFRONT_PRODUCTION_ID" \
    --paths "/*" \
    --region "$AWS_REGION")

INVALIDATION_ID=$(echo "$INVALIDATION_OUTPUT" | jq -r '.Invalidation.Id')
print_success "Invalidation created: $INVALIDATION_ID"

print_info "Waiting for CloudFront invalidation to complete..."
aws cloudfront wait invalidation-completed \
    --distribution-id "$CLOUDFRONT_PRODUCTION_ID" \
    --id "$INVALIDATION_ID" \
    --region "$AWS_REGION"
print_success "Invalidation completed"

# Step 5: Verify deployment
print_info "Verifying deployment..."
if [ -n "$PRODUCTION_URL" ]; then
    sleep 10  # Wait for propagation
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$PRODUCTION_URL")
    if [ "$HTTP_CODE" -eq 200 ]; then
        print_success "Production site is responding (HTTP $HTTP_CODE)"
    else
        print_warning "Production site returned HTTP $HTTP_CODE"
    fi
else
    print_warning "PRODUCTION_URL not set, skipping verification"
fi

echo ""
echo "========================================"
print_success "PRODUCTION DEPLOYMENT COMPLETE!"
echo "========================================"
echo "Version: $VERSION"
echo "Bucket: $S3_BUCKET_PRODUCTION"
echo "Invalidation: $INVALIDATION_ID"
echo "Time: $(date -u +"%Y-%m-%d %H:%M:%S UTC")"
echo ""
echo "If issues arise, rollback with:"
echo "  ./scripts/rollback.sh production <previous-version>"
echo "========================================"
