#!/usr/bin/env bash
# =============================================================================
# Test Script: Database Network Isolation Verification (Zero AWS Cost)
# =============================================================================
# Purpose:
# 1. Verify strict 3-tier network isolation on the MySQL database (Port 3306).
# 2. EXPECTED BEHAVIOR:
#    - From Web Tier (sg_web or Nginx container): Connection BLOCKED / TIMEOUT
#    - From App Tier (sg_app or Flask container): Connection ACCEPTED / SUCCESS
# =============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

EVIDENCE_DIR="../docs/evidence"
LOG_FILE="${EVIDENCE_DIR}/db_isolation_$(date +%Y%m%d_%H%M%S).log"
mkdir -p "${EVIDENCE_DIR}"

log() {
    echo -e "$1" | tee -a "${LOG_FILE}"
}

MODE="${1:-local}" # 'local' for Docker compose testing, or pass RDS endpoint IP/DNS
DB_HOST="${2:-127.0.0.1}"
DB_PORT="${3:-3306}"

log "${BLUE}======================================================================${NC}"
log "${BLUE}   TEST: DATABASE NETWORK ISOLATION (ZERO AWS COST)                   ${NC}"
log "${BLUE}======================================================================${NC}"
log "Timestamp: $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
log "Test Mode: ${MODE}"
log ""

if [ "$MODE" = "docker" ] || [ "$MODE" = "local" ]; then
    log "${YELLOW}[Test 1] Probing MySQL (Port 3306) from Flask App Container...${NC}"
    if docker exec devops_flask_app python3 -c "import socket; s = socket.socket(); s.settimeout(3); s.connect(('mysql', 3306)); s.close(); print('Connected successfully')" 2>/dev/null; then
        log "${GREEN}[PASS] Authorized connectivity confirmed: Flask App Tier reached MySQL.${NC}"
    else
        log "${RED}[FAIL] App tier was unable to reach MySQL.${NC}"
    fi
    log ""

    log "${YELLOW}[Test 2] Probing MySQL (Port 3306) from Nginx Web Container...${NC}"
    if docker exec devops_nginx nc -z -w 3 mysql 3306 2>/dev/null; then
        log "${RED}[FAIL] Security Breach: Nginx Web Tier was able to reach MySQL directly!${NC}"
        exit 1
    else
        log "${GREEN}[PASS] Strict DB isolation confirmed: Nginx Web Tier is BLOCKED from MySQL.${NC}"
    fi
else
    # AWS Network SG mode
    log "Probing target host: ${DB_HOST}:${DB_PORT}..."
    if python3 -c "import socket; s = socket.socket(); s.settimeout(3); s.connect(('${DB_HOST}', int(${DB_PORT}))); s.close()" 2>/dev/null; then
        log "${GREEN}[RESULT] Connection ACCEPTED.${NC}"
    else
        log "${YELLOW}[RESULT] Connection BLOCKED / TIMEOUT.${NC}"
    fi
fi

log ""
log "${GREEN}======================================================================${NC}"
log "${GREEN}[COMPLETE] Database isolation verification recorded in:                ${NC}"
log "${GREEN}${LOG_FILE}${NC}"
log "${GREEN}======================================================================${NC}"
