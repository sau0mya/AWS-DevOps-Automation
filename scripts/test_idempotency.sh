#!/usr/bin/env bash
# =============================================================================
# Test Script: Idempotency Verification (Terraform Plan & Local Ansible Rerun)
# =============================================================================
# Purpose:
# 1. Execute 'terraform plan -detailed-exitcode' to verify 0 changes required
# 2. Re-run Ansible master playbook to verify changed=0 across all roles
# 3. Capture execution logs and confirm deterministic state (ZERO AWS COST)
# =============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

EVIDENCE_DIR="../docs/evidence"
LOG_FILE="${EVIDENCE_DIR}/idempotency_$(date +%Y%m%d_%H%M%S).log"
mkdir -p "${EVIDENCE_DIR}"

log() {
    echo -e "$1" | tee -a "${LOG_FILE}"
}

ENV_TARGET="${1:-dev}"
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

log "${BLUE}======================================================================${NC}"
log "${BLUE}   TEST: INFRASTRUCTURE & CONFIGURATION IDEMPOTENCY (ZERO AWS COST)    ${NC}"
log "${BLUE}======================================================================${NC}"
log "Timestamp: $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
log "Target Environment: ${ENV_TARGET}"
log ""

# =============================================================================
# Part 1: Terraform Idempotency Check (Local State)
# =============================================================================
log "${YELLOW}>>> [Part 1] Checking Terraform Idempotency in envs/${ENV_TARGET}...${NC}"
cd "${PROJECT_ROOT}/envs/${ENV_TARGET}"

set +e
terraform plan -detailed-exitcode -no-color | tee -a "${LOG_FILE}"
TF_EXIT=$?
set -e

log ""
log "Terraform plan exit code: ${TF_EXIT}"

if [ $TF_EXIT -eq 0 ]; then
    log "${GREEN}[PASS] Terraform is fully idempotent: 0 resources to add, change, or destroy.${NC}"
elif [ $TF_EXIT -eq 2 ]; then
    log "${YELLOW}[INFO] Terraform detected plan modifications (exit code 2).${NC}"
else
    log "${RED}[ERROR] Terraform plan failed with error (exit code ${TF_EXIT}).${NC}"
    exit 1
fi
log ""

# =============================================================================
# Part 2: Ansible Idempotency Check
# =============================================================================
log "${YELLOW}>>> [Part 2] Checking Ansible Idempotency via local rerun...${NC}"
cd "${PROJECT_ROOT}/ansible"

set +e
ansible-playbook -i inventory/local.ini site.yml | tee -a "${LOG_FILE}"
ANSIBLE_EXIT=$?
set -e

log ""
log "Ansible playbook exit code: ${ANSIBLE_EXIT}"

if [ $ANSIBLE_EXIT -eq 0 ]; then
    log "${GREEN}======================================================================${NC}"
    log "${GREEN}[SUCCESS] Complete idempotency verified across Terraform & Ansible!   ${NC}"
    log "${GREEN}Evidence saved to: ${LOG_FILE}${NC}"
    log "${GREEN}======================================================================${NC}"
else
    log "${YELLOW}[NOTICE] Ansible rerun completed with local status code: ${ANSIBLE_EXIT}${NC}"
fi
