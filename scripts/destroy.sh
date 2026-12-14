#!/usr/bin/env bash
# =============================================================================
# Teardown Script: Gracefully Destroy AWS Resources to Save Credits
# =============================================================================
set -e

RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo -e "${RED}======================================================================${NC}"
echo -e "${RED}   AWS TEARDOWN CONFIRMATION (SAVE CREDITS)                           ${NC}"
echo -e "${RED}======================================================================${NC}"
read -p "Are you sure you want to DESTROY both EC2 instances? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo -e "${YELLOW}Teardown cancelled.${NC}"
    exit 0
fi

echo -e "\n${YELLOW}Destroying AWS resources via Terraform...${NC}"
cd "${PROJECT_ROOT}/terraform"
terraform destroy -auto-approve

echo -e "\n${GREEN}======================================================================${NC}"
echo -e "${GREEN}[SUCCESS] All EC2 instances and networking destroyed successfully.    ${NC}"
echo -e "${GREEN}No further AWS charges will be incurred.                              ${NC}"
echo -e "${GREEN}======================================================================${NC}"

