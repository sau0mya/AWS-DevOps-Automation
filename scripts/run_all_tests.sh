#!/usr/bin/env bash
# =============================================================================
# Master Test Suite Runner
# =============================================================================
# Executes all test suites and consolidates evidence in docs/evidence/
# =============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

echo -e "${BLUE}======================================================================${NC}"
echo -e "${BLUE}        DEVOPS AWS AUTOMATED TEST SUITE                               ${NC}"
echo -e "${BLUE}======================================================================${NC}"
echo "Available Test Suites:"
echo "1) Drift Correction (test_drift_correction.sh)"
echo "2) Drift Report (test_drift_report.sh)"
echo "3) Service Recovery (test_service_recovery.sh)"
echo "4) Database Isolation (test_db_isolation.sh)"
echo "5) Idempotency Check (test_idempotency.sh)"
echo "6) Destroy and Rebuild (test_destroy_rebuild.sh)"
echo "======================================================================"
echo "Run individual scripts directly with appropriate arguments, e.g.:"
echo "  ./test_drift_correction.sh"
echo "  ./test_db_isolation.sh <rds-endpoint>"
echo "  ./test_idempotency.sh dev"
echo "======================================================================"

