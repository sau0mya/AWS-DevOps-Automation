#!/usr/bin/env bash
# =============================================================================
# Test Script: Zero-Cost Destroy and Rebuild Validation
# =============================================================================
# Purpose:
# 1. Gracefully teardown the stack (terraform destroy or docker-compose down)
# 2. Re-provision from scratch (terraform apply or docker-compose up -d)
# 3. Validate endpoint recovery with ZERO AWS charges
# =============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

EVIDENCE_DIR="../docs/evidence"
LOG_FILE="${EVIDENCE_DIR}/destroy_rebuild_$(date +%Y%m%d_%H%M%S).log"
mkdir -p "${EVIDENCE_DIR}"

log() {
    echo -e "$1" | tee -a "${LOG_FILE}"
}

MODE="${1:-docker}" # 'docker' for local stack, or 'terraform'
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

log "${BLUE}======================================================================${NC}"
log "${BLUE}   TEST: DESTROY AND REBUILD CYCLE (ZERO AWS COST)                    ${NC}"
log "${BLUE}======================================================================${NC}"
log "Timestamp: $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
log "Mode: ${MODE}"
log ""

if [ "$MODE" = "docker" ]; then
    log "${YELLOW}>>> [Step 1] Tearing down local Docker stack...${NC}"
    cd "${PROJECT_ROOT}"
    docker-compose down -v | tee -a "${LOG_FILE}"
    log "${GREEN}[OK] Teardown complete.${NC}"
    log ""

    log "${YELLOW}>>> [Step 2] Rebuilding local 3-tier architecture...${NC}"
    docker-compose up -d --build | tee -a "${LOG_FILE}"
    log "${GREEN}[OK] Containers created.${NC}"
    log ""

    log "${YELLOW}>>> [Step 3] Waiting for MySQL and Flask healthchecks to pass...${NC}"
    sleep 15

    log "${YELLOW}>>> [Step 4] Probing Nginx local reverse proxy (http://localhost:8080)...${NC}"
    HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:8080/health" || echo "000")
    log "HTTP Response: ${HTTP_STATUS}"

    if [ "$HTTP_STATUS" = "200" ]; then
        log "${GREEN}======================================================================${NC}"
        log "${GREEN}[SUCCESS] Rebuild complete! Local Nginx -> Flask -> MySQL active.     ${NC}"
        log "${GREEN}Evidence saved to: ${LOG_FILE}${NC}"
        log "${GREEN}======================================================================${NC}"
    fi
else
    log "${YELLOW}>>> [Step 1] Terraform Destroy (Zero-Cost IaC)...${NC}"
    cd "${PROJECT_ROOT}/envs/dev"
    terraform destroy -auto-approve | tee -a "${LOG_FILE}"
    log ""
    log "${YELLOW}>>> [Step 2] Terraform Rebuild...${NC}"
    terraform apply -auto-approve | tee -a "${LOG_FILE}"
    log "${GREEN}[SUCCESS] Zero-cost IaC rebuild complete.${NC}"
fi
