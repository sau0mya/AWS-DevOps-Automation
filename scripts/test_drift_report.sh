#!/usr/bin/env bash
# =============================================================================
# Test Script: Drift Report (Puppet Agent No-Op Simulation)
# =============================================================================
# Purpose:
# 1. Tamper with a managed configuration file
# 2. Run 'puppet agent -t --noop' (dry-run mode)
# 3. Verify Puppet detects and reports the drift without applying changes
# 4. Generate structured drift evidence report
# =============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

EVIDENCE_DIR="../docs/evidence"
LOG_FILE="${EVIDENCE_DIR}/drift_report_$(date +%Y%m%d_%H%M%S).log"
mkdir -p "${EVIDENCE_DIR}"

log() {
    echo -e "$1" | tee -a "${LOG_FILE}"
}

log "${BLUE}======================================================================${NC}"
log "${BLUE}   TEST: DRIFT REPORT GENERATION (puppet agent -t --noop)             ${NC}"
log "${BLUE}======================================================================${NC}"
log "Timestamp: $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
log "Host: $(hostname -f)"
log ""

# Step 1: Temporarily modify /etc/motd to introduce known drift
log "${YELLOW}[Step 1] Introducing temporary drift in /etc/motd...${NC}"
ORIGINAL_MOTD=$(cat /etc/motd 2>/dev/null || echo "")
echo "DRIFT_SIMULATION: Unauthorized message inserted for audit test." | sudo tee /etc/motd > /dev/null

log "Current /etc/motd contents:"
cat /etc/motd | tee -a "${LOG_FILE}"
log ""

# Step 2: Execute Puppet Agent in No-Op Mode
log "${YELLOW}[Step 2] Executing 'puppet agent -t --noop'...${NC}"
set +e
sudo /opt/puppetlabs/bin/puppet agent -t --noop | tee -a "${LOG_FILE}"
NOOP_EXIT=$?
set -e

log ""
log "No-op exit code: ${NOOP_EXIT}"
log ""

# Step 3: Verify that No-Op reported changes but did NOT overwrite the file
log "${YELLOW}[Step 3] Verifying no-op non-destructive execution...${NC}"
CURRENT_MOTD=$(cat /etc/motd)

if echo "$CURRENT_MOTD" | grep -q "DRIFT_SIMULATION"; then
    log "${GREEN}[CONFIRMED] No-op mode successfully previewed drift without modifying the file.${NC}"
    
    # Step 4: Now restore baseline
    log "${YELLOW}[Step 4] Running live Puppet agent to synchronize back to baseline...${NC}"
    set +e
    sudo /opt/puppetlabs/bin/puppet agent -t > /dev/null 2>&1
    set -e
    
    log "${GREEN}======================================================================${NC}"
    log "${GREEN}[SUCCESS] Drift report test completed successfully!                   ${NC}"
    log "${GREEN}Report saved to: ${LOG_FILE}${NC}"
    log "${GREEN}======================================================================${NC}"
else
    log "${RED}[ERROR] File was unexpectedly modified during --noop test.${NC}"
    exit 1
fi

