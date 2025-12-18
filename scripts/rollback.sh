#!/bin/bash
# ============================================================================
# Rollback Script
# ============================================================================
# Project: tic-tac-toe
# Purpose: Rollback to a previous version
# Usage: ./scripts/rollback.sh <environment> <version>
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
AWS_REGION="${AWS_REGION:-us-east-1}"

# Function to print colored output
print_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Function to display usage
usage() {
    echo "Usage: $0 <environment> <version>"
    echo ""
    echo "Arguments:"
    echo "  environment    Target environment (staging|production)"
    echo "  version        Version to rollback to (e.g., v1.0.0)"
    echo ""
    echo "Environment variables:"
    echo "  S3_BUCKET_STAGING            S3 bucket for staging"
    echo "  S3_BUCKET_PRODUCTION         S3 bucket for production"
    echo "  CLOUDFRONT_STAGING_ID        CloudFront distribution ID for staging"
    echo "  CLOUDFRONT_PRODUCTION_ID     CloudFront distribution ID for production"
    echo ""
    echo "Examples:"
    echo "  $0 staging v1.0.0"
    echo "  $0 production v0.9.0"
    exit 1
}

# Check required arguments
if [ -z "$1" ] || [ -z "$2" ]; then
    print_error "Both environment and version arguments are required"
    usage
fi

ENVIRONMENT="$1"
VERSION="$2"

# Validate environment
if [[ "$ENVIRONMENT" != "staging" && "$ENVIRONMENT" != "production" ]]; then
    print_error "Invalid environment: $ENVIRONMENT"
    exit 1
fi

# Validate version format
if [[ ! "$VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    print_error "Invalid version format: $VERSION"
    print_error "Version must be in format v1.2.3"
    exit 1
fi

echo ""
echo "========================================"
echo "ROLLBACK REQUEST"
echo "========================================"
echo "Environment: ${ENVIRONMENT^^}"
echo "Target Version: $VERSION"
echo "Time: $(date -u +"%Y-%m-%d %H:%M:%S UTC")"
echo "========================================"
echo ""

# Safety confirmation for production
if [ "$ENVIRONMENT" == "production" ]; then
    print_warning "You are about to rollback PRODUCTION!"
    print_warning "This will affect live users."
    echo ""
    read -p "Type 'ROLLBACK' to confirm: " CONFIRM
    if [ "$CONFIRM" != "ROLLBACK" ]; then
        print_error "Rollback cancelled"
        exit 1
    fi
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

# Check AWS credentials
if ! aws sts get-caller-identity &> /dev/null; then
    print_error "AWS credentials are not configured or invalid"
    exit 1
fi

# Check if git tag exists
print_info "Checking if version $VERSION exists..."
if ! git rev-parse "$VERSION" &> /dev/null; then
    print_error "Version $VERSION not found in git"
    print_info "Available versions:"
    git tag -l "v*" | tail -10
    exit 1
fi
print_success "Version $VERSION found"

# Create temporary directory for rollback build
ROLLBACK_DIR=$(mktemp -d)
trap "rm -rf $ROLLBACK_DIR" EXIT

print_info "Creating rollback build in temporary directory..."

# Clone and checkout the version
cd "$ROLLBACK_DIR"
git clone "$PROJECT_ROOT" rollback-build 2>/dev/null || {
    print_error "Failed to clone repository"
    exit 1
}
cd rollback-build
git checkout "$VERSION" 2>/dev/null || {
    print_error "Failed to checkout version $VERSION"
    exit 1
}

print_success "Checked out version $VERSION"

# Install dependencies and build
print_info "Installing dependencies..."
npm ci --silent

print_info "Building application..."
VITE_ENV="$ENVIRONMENT" npm run build --silent

DIST_DIR="$ROLLBACK_DIR/rollback-build/dist"

if [ ! -d "$DIST_DIR" ] || [ ! -f "$DIST_DIR/index.html" ]; then
    print_error "Build failed - dist directory or index.html not found"
    exit 1
fi
print_success "Build completed"

# Deploy rollback
print_info "Deploying rollback to $ENVIRONMENT..."

# Sync static assets
aws s3 sync "$DIST_DIR" "s3://$S3_BUCKET" \
    --delete \
    --cache-control "public, max-age=31536000, immutable" \
    --exclude "index.html" \
    --exclude "*.json" \
    --region "$AWS_REGION"

# Upload index.html with rollback metadata
aws s3 cp "$DIST_DIR/index.html" "s3://$S3_BUCKET/index.html" \
    --cache-control "no-cache, no-store, must-revalidate" \
    --metadata "version=$VERSION,rollback=true,rolled-back-at=$(date -u +%Y%m%dT%H%M%SZ)" \
    --region "$AWS_REGION"

# Upload JSON files
aws s3 sync "$DIST_DIR" "s3://$S3_BUCKET" \
    --exclude "*" \
    --include "*.json" \
    --cache-control "public, max-age=3600" \
    --region "$AWS_REGION"

print_success "Files uploaded to S3"

# Invalidate CloudFront
print_info "Invalidating CloudFront cache..."
INVALIDATION_OUTPUT=$(aws cloudfront create-invalidation \
    --distribution-id "$CLOUDFRONT_ID" \
    --paths "/*" \
    --region "$AWS_REGION")

INVALIDATION_ID=$(echo "$INVALIDATION_OUTPUT" | jq -r '.Invalidation.Id' 2>/dev/null || echo "")

if [ -n "$INVALIDATION_ID" ]; then
    print_success "Invalidation created: $INVALIDATION_ID"

    print_info "Waiting for invalidation to complete..."
    aws cloudfront wait invalidation-completed \
        --distribution-id "$CLOUDFRONT_ID" \
        --id "$INVALIDATION_ID" \
        --region "$AWS_REGION"
    print_success "Invalidation completed"
fi

echo ""
echo "========================================"
print_success "ROLLBACK COMPLETE!"
echo "========================================"
echo "Environment: ${ENVIRONMENT^^}"
echo "Rolled back to: $VERSION"
echo "Time: $(date -u +"%Y-%m-%d %H:%M:%S UTC")"
echo "========================================"
