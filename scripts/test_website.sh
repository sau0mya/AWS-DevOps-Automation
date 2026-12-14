#!/usr/bin/env bash
# =============================================================================
# Verification Script: Tests Application Server HTTP Availability
# =============================================================================
set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

TARGET_IP="${1}"

if [ -z "$TARGET_IP" ]; then
    PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
    if [ -f "${PROJECT_ROOT}/terraform/terraform.tfstate" ]; then
        cd "${PROJECT_ROOT}/terraform"
        TARGET_IP=$(terraform output -raw application_public_ip 2>/dev/null || echo "")
    fi
fi

if [ -z "$TARGET_IP" ]; then
    echo "Usage: ./test_website.sh <APPLICATION_SERVER_PUBLIC_IP>"
    exit 1
fi

echo -e "${BLUE}======================================================================${NC}"
echo -e "${BLUE}   VERIFYING NGINX WEB APPLICATION AVAILABILITY                       ${NC}"
echo -e "${BLUE}======================================================================${NC}"
echo "Target: http://${TARGET_IP}"
echo ""

echo -e "${YELLOW}Querying HTTP response headers...${NC}"
curl -I -s "http://${TARGET_IP}" || true

HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "http://${TARGET_IP}" || echo "000")

echo ""
if [ "$HTTP_STATUS" = "200" ]; then
    echo -e "${GREEN}======================================================================${NC}"
    echo -e "${GREEN}[PASS] Nginx website is ONLINE and responding with HTTP 200 OK!        ${NC}"
    echo -e "${GREEN}Open in browser: http://${TARGET_IP}${NC}"
    echo -e "${GREEN}======================================================================${NC}"
else
    echo -e "${RED}======================================================================${NC}"
    echo -e "${RED}[FAIL] Received HTTP Status: ${HTTP_STATUS}. Check instance security group.${NC}"
    echo -e "${RED}======================================================================${NC}"
    exit 1
fi

