#!/bin/bash
# ============================================================================
# Verify Deployment Script
# ============================================================================
# Project: tic-tac-toe
# Purpose: Comprehensive verification of a deployment
# Usage: ./scripts/verify-deployment.sh <environment>
# ============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Default values
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AWS_REGION="${AWS_REGION:-us-east-1}"

# Function to print colored output
print_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[PASS]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARN]${NC} $1"; }
print_error() { echo -e "${RED}[FAIL]${NC} $1"; }
print_section() { echo -e "\n${CYAN}=== $1 ===${NC}\n"; }

# Function to display usage
usage() {
    echo "Usage: $0 <environment>"
    echo ""
    echo "Arguments:"
    echo "  environment    Target environment (staging|production)"
    echo ""
    echo "Environment variables:"
    echo "  STAGING_URL / PRODUCTION_URL           Site URLs"
    echo "  S3_BUCKET_STAGING / S3_BUCKET_PRODUCTION"
    echo "  CLOUDFRONT_STAGING_ID / CLOUDFRONT_PRODUCTION_ID"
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
    exit 1
fi

# Set environment-specific variables
if [ "$ENVIRONMENT" == "staging" ]; then
    URL="${STAGING_URL}"
    S3_BUCKET="${S3_BUCKET_STAGING}"
    CLOUDFRONT_ID="${CLOUDFRONT_STAGING_ID}"
else
    URL="${PRODUCTION_URL}"
    S3_BUCKET="${S3_BUCKET_PRODUCTION}"
    CLOUDFRONT_ID="${CLOUDFRONT_PRODUCTION_ID}"
fi

echo ""
echo "========================================"
echo "DEPLOYMENT VERIFICATION"
echo "========================================"
echo "Environment: ${ENVIRONMENT^^}"
echo "URL: ${URL:-'not set'}"
echo "Time: $(date -u +"%Y-%m-%d %H:%M:%S UTC")"
echo "========================================"

TOTAL_CHECKS=0
PASSED_CHECKS=0
FAILED_CHECKS=0
WARNING_CHECKS=0

# Function to record check result
check_result() {
    ((TOTAL_CHECKS++))
    case "$1" in
        pass)
            ((PASSED_CHECKS++))
            print_success "$2"
            ;;
        fail)
            ((FAILED_CHECKS++))
            print_error "$2"
            ;;
        warn)
            ((WARNING_CHECKS++))
            print_warning "$2"
            ;;
    esac
}

# ============================================================================
# SECTION 1: S3 Verification
# ============================================================================
print_section "S3 Bucket Verification"

if [ -n "$S3_BUCKET" ]; then
    # Check bucket exists
    if aws s3 ls "s3://$S3_BUCKET" &>/dev/null; then
        check_result pass "S3 bucket exists: $S3_BUCKET"

        # Check index.html exists
        if aws s3 ls "s3://$S3_BUCKET/index.html" &>/dev/null; then
            check_result pass "index.html exists in bucket"

            # Get index.html metadata
            METADATA=$(aws s3api head-object --bucket "$S3_BUCKET" --key "index.html" 2>/dev/null || echo "{}")

            # Check cache control
            CACHE_CONTROL=$(echo "$METADATA" | jq -r '.CacheControl // empty')
            if [[ "$CACHE_CONTROL" == *"no-cache"* ]]; then
                check_result pass "index.html has correct cache control"
            else
                check_result warn "index.html cache control: ${CACHE_CONTROL:-not set}"
            fi

            # Check for version metadata
            VERSION=$(echo "$METADATA" | jq -r '.Metadata.version // empty')
            if [ -n "$VERSION" ]; then
                print_info "Deployed version: $VERSION"
            fi
        else
            check_result fail "index.html not found in bucket"
        fi

        # Check for assets
        ASSET_COUNT=$(aws s3 ls "s3://$S3_BUCKET/assets/" 2>/dev/null | wc -l | tr -d ' ')
        if [ "$ASSET_COUNT" -gt 0 ]; then
            check_result pass "Assets found: $ASSET_COUNT files"
        else
            check_result warn "No assets directory found"
        fi
    else
        check_result fail "S3 bucket not accessible: $S3_BUCKET"
    fi
else
    check_result warn "S3_BUCKET_${ENVIRONMENT^^} not set, skipping S3 checks"
fi

# ============================================================================
# SECTION 2: CloudFront Verification
# ============================================================================
print_section "CloudFront Distribution Verification"

if [ -n "$CLOUDFRONT_ID" ]; then
    # Get distribution status
    CF_STATUS=$(aws cloudfront get-distribution --id "$CLOUDFRONT_ID" 2>/dev/null)

    if [ -n "$CF_STATUS" ]; then
        # Check distribution status
        DIST_STATUS=$(echo "$CF_STATUS" | jq -r '.Distribution.Status')
        if [ "$DIST_STATUS" == "Deployed" ]; then
            check_result pass "CloudFront distribution status: Deployed"
        else
            check_result warn "CloudFront distribution status: $DIST_STATUS"
        fi

        # Check if enabled
        ENABLED=$(echo "$CF_STATUS" | jq -r '.Distribution.DistributionConfig.Enabled')
        if [ "$ENABLED" == "true" ]; then
            check_result pass "CloudFront distribution is enabled"
        else
            check_result fail "CloudFront distribution is disabled"
        fi

        # Get domain name
        CF_DOMAIN=$(echo "$CF_STATUS" | jq -r '.Distribution.DomainName')
        print_info "CloudFront domain: $CF_DOMAIN"

        # Check for pending invalidations
        PENDING=$(aws cloudfront list-invalidations --distribution-id "$CLOUDFRONT_ID" \
            --query "InvalidationList.Items[?Status=='InProgress'].Id" --output text)
        if [ -n "$PENDING" ]; then
            check_result warn "Pending invalidations: $PENDING"
        else
            check_result pass "No pending invalidations"
        fi
    else
        check_result fail "CloudFront distribution not found: $CLOUDFRONT_ID"
    fi
else
    check_result warn "CLOUDFRONT_${ENVIRONMENT^^}_ID not set, skipping CloudFront checks"
fi

# ============================================================================
# SECTION 3: HTTP Verification
# ============================================================================
print_section "HTTP Verification"

if [ -n "$URL" ]; then
    # Basic HTTP check
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -L "$URL" --max-time 30)

    if [ "$HTTP_CODE" -eq 200 ]; then
        check_result pass "HTTP response: 200 OK"
    else
        check_result fail "HTTP response: $HTTP_CODE"
    fi

    # Response time check
    RESPONSE_TIME=$(curl -s -o /dev/null -w "%{time_total}" -L "$URL" --max-time 30)
    RESPONSE_MS=$(echo "$RESPONSE_TIME * 1000" | bc | cut -d'.' -f1)

    if [ "$RESPONSE_MS" -lt 2000 ]; then
        check_result pass "Response time: ${RESPONSE_MS}ms"
    else
        check_result warn "Response time: ${RESPONSE_MS}ms (slow)"
    fi

    # Content check
    CONTENT=$(curl -s -L "$URL" --max-time 30)

    if echo "$CONTENT" | grep -q "Tic-Tac-Toe"; then
        check_result pass "Page content verified"
    else
        check_result fail "Expected content not found"
    fi

    if echo "$CONTENT" | grep -q 'id="root"'; then
        check_result pass "React root element found"
    else
        check_result fail "React root element not found"
    fi
else
    check_result warn "${ENVIRONMENT^^}_URL not set, skipping HTTP checks"
fi

# ============================================================================
# SECTION 4: SSL/TLS Verification
# ============================================================================
print_section "SSL/TLS Verification"

if [ -n "$URL" ] && [[ "$URL" == https://* ]]; then
    # Extract hostname
    HOSTNAME=$(echo "$URL" | sed 's|https://||' | cut -d'/' -f1)

    # Check SSL certificate
    SSL_INFO=$(echo | openssl s_client -servername "$HOSTNAME" -connect "$HOSTNAME:443" 2>/dev/null)

    if echo "$SSL_INFO" | grep -q "Verify return code: 0"; then
        check_result pass "SSL certificate is valid"
    else
        check_result warn "SSL certificate verification issue"
    fi

    # Check certificate expiry
    EXPIRY=$(echo "$SSL_INFO" | openssl x509 -noout -enddate 2>/dev/null | cut -d'=' -f2)
    if [ -n "$EXPIRY" ]; then
        EXPIRY_EPOCH=$(date -d "$EXPIRY" +%s 2>/dev/null || date -j -f "%b %d %H:%M:%S %Y %Z" "$EXPIRY" +%s 2>/dev/null)
        NOW_EPOCH=$(date +%s)
        DAYS_LEFT=$(( (EXPIRY_EPOCH - NOW_EPOCH) / 86400 ))

        if [ "$DAYS_LEFT" -gt 30 ]; then
            check_result pass "SSL certificate expires in $DAYS_LEFT days"
        elif [ "$DAYS_LEFT" -gt 7 ]; then
            check_result warn "SSL certificate expires in $DAYS_LEFT days"
        else
            check_result fail "SSL certificate expires in $DAYS_LEFT days (URGENT)"
        fi
    fi
else
    check_result warn "Not using HTTPS or URL not set"
fi

# ============================================================================
# SECTION 5: Security Headers
# ============================================================================
print_section "Security Headers"

if [ -n "$URL" ]; then
    HEADERS=$(curl -s -I -L "$URL" --max-time 30)

    # X-Content-Type-Options
    if echo "$HEADERS" | grep -qi "x-content-type-options: nosniff"; then
        check_result pass "X-Content-Type-Options: nosniff"
    else
        check_result warn "X-Content-Type-Options header missing"
    fi

    # X-Frame-Options
    if echo "$HEADERS" | grep -qi "x-frame-options"; then
        check_result pass "X-Frame-Options header present"
    else
        check_result warn "X-Frame-Options header missing"
    fi

    # Strict-Transport-Security
    if echo "$HEADERS" | grep -qi "strict-transport-security"; then
        check_result pass "Strict-Transport-Security header present"
    else
        check_result warn "Strict-Transport-Security header missing"
    fi

    # X-XSS-Protection (deprecated but good to have)
    if echo "$HEADERS" | grep -qi "x-xss-protection"; then
        check_result pass "X-XSS-Protection header present"
    fi
fi

# ============================================================================
# SECTION 6: CloudFront Headers
# ============================================================================
print_section "CloudFront Response Headers"

if [ -n "$URL" ]; then
    HEADERS=$(curl -s -I -L "$URL" --max-time 30)

    # X-Cache
    X_CACHE=$(echo "$HEADERS" | grep -i "x-cache:" | head -1)
    if [ -n "$X_CACHE" ]; then
        check_result pass "CloudFront X-Cache: $X_CACHE"
    else
        check_result warn "CloudFront X-Cache header not found"
    fi

    # Via header
    VIA=$(echo "$HEADERS" | grep -i "via:" | head -1)
    if echo "$VIA" | grep -qi "cloudfront"; then
        check_result pass "Request served via CloudFront"
    fi

    # X-Amz-Cf-Pop
    CF_POP=$(echo "$HEADERS" | grep -i "x-amz-cf-pop:" | head -1)
    if [ -n "$CF_POP" ]; then
        print_info "CloudFront POP: $CF_POP"
    fi
fi

# ============================================================================
# Summary
# ============================================================================
echo ""
echo "========================================"
echo "VERIFICATION SUMMARY"
echo "========================================"
echo -e "Total Checks:  $TOTAL_CHECKS"
echo -e "${GREEN}Passed:${NC}        $PASSED_CHECKS"
echo -e "${YELLOW}Warnings:${NC}      $WARNING_CHECKS"
echo -e "${RED}Failed:${NC}        $FAILED_CHECKS"
echo "========================================"

if [ "$FAILED_CHECKS" -gt 0 ]; then
    echo ""
    print_error "Verification FAILED - $FAILED_CHECKS critical issues found"
    echo ""
    exit 1
elif [ "$WARNING_CHECKS" -gt 3 ]; then
    echo ""
    print_warning "Verification PASSED with warnings - review recommended"
    echo ""
    exit 0
else
    echo ""
    print_success "Verification PASSED - deployment is healthy"
    echo ""
    exit 0
fi
