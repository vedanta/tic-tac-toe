#!/bin/bash
# ============================================================================
# Smoke Test Script
# ============================================================================
# Project: tic-tac-toe
# Purpose: Run basic smoke tests against a deployed environment
# Usage: ./scripts/smoke-test.sh <url>
# ============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[PASS]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARN]${NC} $1"; }
print_error() { echo -e "${RED}[FAIL]${NC} $1"; }

# Function to display usage
usage() {
    echo "Usage: $0 <url>"
    echo ""
    echo "Arguments:"
    echo "  url    The URL to test (e.g., https://staging.example.com)"
    echo ""
    echo "Environment variable alternative:"
    echo "  STAGING_URL       URL for staging environment"
    echo "  PRODUCTION_URL    URL for production environment"
    echo ""
    echo "Examples:"
    echo "  $0 https://staging.example.com"
    echo "  STAGING_URL=https://staging.example.com $0 staging"
    exit 1
}

# Determine URL
if [ -z "$1" ]; then
    print_error "URL argument is required"
    usage
fi

# Support environment aliases
case "$1" in
    staging)
        URL="${STAGING_URL}"
        if [ -z "$URL" ]; then
            print_error "STAGING_URL environment variable is not set"
            exit 1
        fi
        ;;
    production)
        URL="${PRODUCTION_URL}"
        if [ -z "$URL" ]; then
            print_error "PRODUCTION_URL environment variable is not set"
            exit 1
        fi
        ;;
    *)
        URL="$1"
        ;;
esac

# Remove trailing slash
URL="${URL%/}"

echo ""
echo "========================================"
echo "SMOKE TESTS"
echo "========================================"
echo "Target URL: $URL"
echo "Time: $(date -u +"%Y-%m-%d %H:%M:%S UTC")"
echo "========================================"
echo ""

FAILED=0
PASSED=0
WARNINGS=0

# Test 1: HTTP Response
echo "--- Test 1: HTTP Response ---"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -L "$URL" --max-time 30)

if [ "$HTTP_CODE" -eq 200 ]; then
    print_success "HTTP response is 200 OK"
    ((PASSED++))
elif [ "$HTTP_CODE" -ge 200 ] && [ "$HTTP_CODE" -lt 300 ]; then
    print_warning "HTTP response is $HTTP_CODE (expected 200)"
    ((WARNINGS++))
else
    print_error "HTTP response is $HTTP_CODE (expected 200)"
    ((FAILED++))
fi
echo ""

# Test 2: Response Time
echo "--- Test 2: Response Time ---"
RESPONSE_TIME=$(curl -s -o /dev/null -w "%{time_total}" -L "$URL" --max-time 30)
RESPONSE_MS=$(echo "$RESPONSE_TIME * 1000" | bc | cut -d'.' -f1)

if [ "$RESPONSE_MS" -lt 1000 ]; then
    print_success "Response time: ${RESPONSE_MS}ms (< 1000ms)"
    ((PASSED++))
elif [ "$RESPONSE_MS" -lt 3000 ]; then
    print_warning "Response time: ${RESPONSE_MS}ms (< 3000ms but slow)"
    ((WARNINGS++))
else
    print_error "Response time: ${RESPONSE_MS}ms (> 3000ms - too slow)"
    ((FAILED++))
fi
echo ""

# Test 3: Page Content
echo "--- Test 3: Page Content ---"
CONTENT=$(curl -s -L "$URL" --max-time 30)

if echo "$CONTENT" | grep -q "Tic-Tac-Toe"; then
    print_success "Page contains 'Tic-Tac-Toe'"
    ((PASSED++))
else
    print_error "Page does not contain 'Tic-Tac-Toe'"
    ((FAILED++))
fi
echo ""

# Test 4: React Root Element
echo "--- Test 4: React Root Element ---"
if echo "$CONTENT" | grep -q 'id="root"'; then
    print_success "React root element found"
    ((PASSED++))
else
    print_error "React root element not found"
    ((FAILED++))
fi
echo ""

# Test 5: JavaScript Files
echo "--- Test 5: JavaScript Files ---"
if echo "$CONTENT" | grep -qE '<script.*src.*\.js'; then
    print_success "JavaScript files referenced"
    ((PASSED++))
else
    print_warning "No JavaScript files found in HTML"
    ((WARNINGS++))
fi
echo ""

# Test 6: CSS Files
echo "--- Test 6: CSS Files ---"
if echo "$CONTENT" | grep -qE '<link.*href.*\.css'; then
    print_success "CSS files referenced"
    ((PASSED++))
else
    print_warning "No CSS files found in HTML (may be inlined)"
    ((WARNINGS++))
fi
echo ""

# Test 7: No Error Messages
echo "--- Test 7: Error Messages ---"
if echo "$CONTENT" | grep -qiE 'error|exception|undefined|null'; then
    print_warning "Potential error messages found in page"
    ((WARNINGS++))
else
    print_success "No obvious error messages"
    ((PASSED++))
fi
echo ""

# Test 8: HTTPS
echo "--- Test 8: HTTPS ---"
if [[ "$URL" == https://* ]]; then
    print_success "Using HTTPS"
    ((PASSED++))
else
    print_warning "Not using HTTPS"
    ((WARNINGS++))
fi
echo ""

# Test 9: Security Headers
echo "--- Test 9: Security Headers ---"
HEADERS=$(curl -s -I -L "$URL" --max-time 30)

if echo "$HEADERS" | grep -qi "x-content-type-options"; then
    print_success "X-Content-Type-Options header present"
    ((PASSED++))
else
    print_warning "X-Content-Type-Options header missing"
    ((WARNINGS++))
fi
echo ""

# Test 10: CloudFront Headers
echo "--- Test 10: CloudFront Headers ---"
if echo "$HEADERS" | grep -qi "x-cache"; then
    CACHE_STATUS=$(echo "$HEADERS" | grep -i "x-cache" | head -1)
    print_success "CloudFront X-Cache header: $CACHE_STATUS"
    ((PASSED++))
elif echo "$HEADERS" | grep -qi "cloudfront"; then
    print_success "CloudFront headers detected"
    ((PASSED++))
else
    print_warning "CloudFront headers not detected"
    ((WARNINGS++))
fi
echo ""

# Summary
echo "========================================"
echo "SMOKE TEST RESULTS"
echo "========================================"
echo -e "${GREEN}Passed:${NC}   $PASSED"
echo -e "${YELLOW}Warnings:${NC} $WARNINGS"
echo -e "${RED}Failed:${NC}   $FAILED"
echo "========================================"

if [ "$FAILED" -gt 0 ]; then
    echo ""
    print_error "Smoke tests FAILED"
    exit 1
else
    echo ""
    print_success "All critical smoke tests PASSED"
    exit 0
fi
