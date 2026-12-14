#!/usr/bin/env bash
# =============================================================================
# Test Script: Drift Correction (Manual sshd_config Modification)
# =============================================================================
# Purpose:
# 1. Deliberately tamper with /etc/ssh/sshd_config (enable root login & passwords)
# 2. Verify drift has occurred
# 3. Trigger Puppet agent run to enforce baseline policy
# 4. Confirm Puppet automatically corrected the configuration back to hardened state
# =============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

EVIDENCE_DIR="../docs/evidence"
LOG_FILE="${EVIDENCE_DIR}/drift_correction_$(date +%Y%m%d_%H%M%S).log"
mkdir -p "${EVIDENCE_DIR}"

log() {
    echo -e "$1" | tee -a "${LOG_FILE}"
}

log "${BLUE}======================================================================${NC}"
log "${BLUE}   TEST: DRIFT CORRECTION VIA PUPPET (sshd_config)                    ${NC}"
log "${BLUE}======================================================================${NC}"
log "Timestamp: $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
log "Host: $(hostname -f) ($(hostname -I | awk '{print $1}'))"
log ""

# Step 1: Inspect baseline state
log "${YELLOW}[Step 1] Inspecting initial baseline sshd_config state...${NC}"
grep -E '^(PermitRootLogin|PasswordAuthentication)' /etc/ssh/sshd_config | tee -a "${LOG_FILE}" || true
log ""

# Step 2: Inject drift
log "${YELLOW}[Step 2] Injecting intentional drift into /etc/ssh/sshd_config...${NC}"
sudo sed -i 's/^PermitRootLogin no/PermitRootLogin yes/' /etc/ssh/sshd_config
sudo sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config

log "Verifying tampered state:"
grep -E '^(PermitRootLogin|PasswordAuthentication)' /etc/ssh/sshd_config | tee -a "${LOG_FILE}"

if grep -q "PermitRootLogin yes" /etc/ssh/sshd_config && grep -q "PasswordAuthentication yes" /etc/ssh/sshd_config; then
    log "${RED}[DRIFT INJECTED] Configuration is now in non-compliant state.${NC}"
else
    log "${RED}[ERROR] Failed to inject drift into sshd_config.${NC}"
    exit 1
fi
log ""

# Step 3: Trigger Puppet agent remediation
log "${YELLOW}[Step 3] Running Puppet agent to remediate drift...${NC}"
set +e
sudo /opt/puppetlabs/bin/puppet agent -t | tee -a "${LOG_FILE}"
PUPPET_EXIT=$?
set -e

log ""
log "Puppet exit code: ${PUPPET_EXIT} (Exit code 2 indicates changes were applied successfully)"
log ""

# Step 4: Verify remediation
log "${YELLOW}[Step 4] Verifying remediated sshd_config state...${NC}"
grep -E '^(PermitRootLogin|PasswordAuthentication)' /etc/ssh/sshd_config | tee -a "${LOG_FILE}"

ROOT_LOGIN=$(grep "^PermitRootLogin" /etc/ssh/sshd_config | awk '{print $2}')
PASS_AUTH=$(grep "^PasswordAuthentication" /etc/ssh/sshd_config | awk '{print $2}')

if [ "$ROOT_LOGIN" = "no" ] && [ "$PASS_AUTH" = "no" ]; then
    log ""
    log "${GREEN}======================================================================${NC}"
    log "${GREEN}[SUCCESS] Drift corrected! Puppet successfully restored hardened state.${NC}"
    log "${GREEN}PermitRootLogin = ${ROOT_LOGIN} | PasswordAuthentication = ${PASS_AUTH}${NC}"
    log "${GREEN}Evidence saved to: ${LOG_FILE}${NC}"
    log "${GREEN}======================================================================${NC}"
else
    log ""
    log "${RED}======================================================================${NC}"
    log "${RED}[FAILED] sshd_config is still in non-compliant state.${NC}"
    log "${RED}======================================================================${NC}"
    exit 1
fi

