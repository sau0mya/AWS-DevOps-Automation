# Test & Audit Evidence Documentation

This directory contains test outputs, drift reports, service recovery logs, and screenshots gathered during environment testing and auditing.

---

## Evidence Inventory & Test Matrix

| Test Case | Script | Evidence File | Validation Criteria |
|-----------|--------|---------------|---------------------|
| **1. Drift Correction** | `scripts/test_drift_correction.sh` | `drift_correction_*.log` | Tampered `sshd_config` restored to `PermitRootLogin no` & `PasswordAuthentication no` |
| **2. Drift Report** | `scripts/test_drift_report.sh` | `drift_report_*.log` | `puppet agent -t --noop` detects drift without modifying live files |
| **3. Service Recovery** | `scripts/test_service_recovery.sh` | `service_recovery_*.log` | Stopped `nginx` service automatically recovered to `active (running)` |
| **4. DB Network Isolation** | `scripts/test_db_isolation.sh` | `db_isolation_*.log` | Port 3306 reachable from App tier, but connection times out / blocked from Web and Mgmt tiers |
| **5. Idempotency** | `scripts/test_idempotency.sh` | `idempotency_*.log` | `terraform plan` returns 0 changes (exit code 0); Ansible re-run reports 0 state changes |
| **6. Destroy & Rebuild** | `scripts/test_destroy_rebuild.sh` | `destroy_rebuild_*.log` | Full teardown and re-provisioning yields healthy ALB HTTP 200 response |

---

## Log & Screenshot Ingestion

When executing tests, output logs will be written automatically to this directory:
```bash
cd scripts
./test_drift_correction.sh
./test_drift_report.sh
./test_service_recovery.sh
./test_db_isolation.sh <rds-endpoint>
./test_idempotency.sh dev
```

For UI and network evidence:
- Save browser screenshots of the Flask dashboard to `docs/evidence/alb_dashboard_dev.png` and `docs/evidence/alb_dashboard_prod.png`.
- Save AWS Console security group rule screenshots to `docs/evidence/sg_rules.png`.

