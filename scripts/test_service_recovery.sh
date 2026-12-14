#!/usr/bin/env bash
# =============================================================================
# Test Script: Service Recovery via Puppet (Nginx Stop & Recovery)
# =============================================================================
# Purpose:
# 1. Verify Nginx service is running
# 2. Intentionally stop Nginx service (systemctl stop nginx)
# 3. Confirm Nginx is inactive
# 4. Trigger Puppet agent run to enforce webstack::nginx (ensure => running)
# 5. Confirm Puppet automatically recovers Nginx to active running state
# =============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

EVIDENCE_DIR="../docs/evidence"
LOG_FILE="${EVIDENCE_DIR}/service_recovery_$(date +%Y%m%d_%H%M%S).log"
mkdir -p "${EVIDENCE_DIR}"

log() {
    echo -e "$1" | tee -a "${LOG_FILE}"
}

log "${BLUE}======================================================================${NC}"
log "${BLUE}   TEST: SERVICE RECOVERY VIA PUPPET (Nginx)                          ${NC}"
log "${BLUE}======================================================================${NC}"
log "Timestamp: $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
log "Host: $(hostname -f) ($(hostname -I | awk '{print $1}'))"
log ""

# Step 1: Check initial service state
log "${YELLOW}[Step 1] Checking initial Nginx service status...${NC}"
INITIAL_STATUS=$(systemctl is-active nginx || echo "inactive")
log "Initial Nginx status: ${INITIAL_STATUS}"

if [ "$INITIAL_STATUS" != "active" ]; then
    log "${YELLOW}Starting Nginx to establish baseline...${NC}"
    sudo systemctl start nginx
fi
log "${GREEN}[OK] Nginx is running.${NC}"
log ""

# Step 2: Stop Nginx service to simulate failure
log "${YELLOW}[Step 2] Simulating service failure: stopping Nginx...${NC}"
sudo systemctl stop nginx

set +e
STOPPED_STATUS=$(systemctl is-active nginx)
set -e

log "Nginx status after manual stop: ${STOPPED_STATUS}"
if [ "$STOPPED_STATUS" = "inactive" ] || [ "$STOPPED_STATUS" = "failed" ]; then
    log "${RED}[SERVICE DOWN] Nginx is stopped as expected for failure simulation.${NC}"
else
    log "${RED}[ERROR] Nginx failed to stop.${NC}"
    exit 1
fi
log ""

# Step 3: Trigger Puppet agent remediation
log "${YELLOW}[Step 3] Running Puppet agent to recover Nginx service...${NC}"
set +e
sudo /opt/puppetlabs/bin/puppet agent -t | tee -a "${LOG_FILE}"
PUPPET_EXIT=$?
set -e

log ""
log "Puppet exit code: ${PUPPET_EXIT}"
log ""

# Step 4: Verify Nginx recovery
log "${YELLOW}[Step 4] Verifying Nginx service status after Puppet execution...${NC}"
RECOVERED_STATUS=$(systemctl is-active nginx || echo "inactive")
log "Nginx status after Puppet run: ${RECOVERED_STATUS}"

if [ "$RECOVERED_STATUS" = "active" ]; then
    log ""
    # Test HTTP endpoint
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://127.0.0.1/health || echo "000")
    log "Local HTTP /health response code: ${HTTP_CODE}"
    
    log "${GREEN}======================================================================${NC}"
    log "${GREEN}[SUCCESS] Service Recovery verified! Puppet restored Nginx to active.${NC}"
    log "${GREEN}Evidence saved to: ${LOG_FILE}${NC}"
    log "${GREEN}======================================================================${NC}"
else
    log ""
    log "${RED}======================================================================${NC}"
    log "${RED}[FAILED] Nginx service was NOT recovered by Puppet.${NC}"
    log "${RED}======================================================================${NC}"
    exit 1
fi

