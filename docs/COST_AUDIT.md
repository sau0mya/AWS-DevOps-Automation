# AWS Cost Audit & Zero-Cost Architecture Analysis

This document provides a comprehensive audit of all resources previously defined in this DevOps project, detailing their cost implications, why they were removed or refactored, and how zero-cost compliance (₹0 / $0.00) is guaranteed.

---

## 1. Cost Audit Matrix: Previous vs. Redesigned Architecture

| Component / Resource | Previous AWS Resource | Estimated Monthly AWS Cost | Risk Factor | Redesigned Zero-Cost Solution |
|----------------------|-----------------------|----------------------------|-------------|-------------------------------|
| **Remote State Backend** | S3 Bucket + DynamoDB Table | ~$0.10 - $1.00+ | Storage, API requests, active DynamoDB capacity | **Local State (`backend "local"`)**: 100% free, runs locally with zero cloud API requests. |
| **NAT Gateway** | `aws_nat_gateway` + `aws_eip` | **~$36.00 / month** ($0.045/hr + $0.045/GB processed + $0.005/hr EIP) | **HIGH**: NOT eligible for Free Tier. Guaranteed recurring bill. | **REMOVED**: Direct Internet Gateway routing or local network stack. |
| **Load Balancer** | Application Load Balancer (`aws_lb`) | **~$16.20 - $22.00+ / month** ($0.0225/hr + LCU fees) | **HIGH**: Incurs hourly base charges + LCU traffic fees. | **Nginx Local / Container Load Balancer**: Nginx performs reverse proxying and upstream load balancing on port 80/8080 with ₹0 cost. |
| **Relational Database** | RDS MySQL 8.0 (`aws_db_instance`) | **~$15.00 - $60.00+ / month** (Single-AZ: ~$15, Multi-AZ: ~$30-$60 + GP3 storage + backup snapshots) | **HIGH**: Multi-AZ is billable. Free tier expires after 12 months. Exceeding 20GB incurs charges. | **Local / Containerized MySQL 8.0**: Full MySQL database running locally via Docker or native service. |
| **EC2 Compute Cluster** | 5 EC2 instances (`t3.small` x1, `t3.micro` x4) | **~$35.00 - $50.00+ / month** | **HIGH**: `t3.small` is NOT in the 750-hr free tier. 5 instances consume 750 hours in ~6 days. | **Localhost / Docker Containers**: Zero cloud compute charges. Zero-cost AWS VPC/Security Group IaC for cloud architecture concepts. |
| **Public IPv4 Addresses** | 2-5 Public IPv4 addresses | **~$7.20 - $18.00 / month** ($0.005/hr per IPv4 address since Feb 2024) | **MEDIUM/HIGH**: AWS now bills for ALL public IPv4 addresses, even when attached. | **REMOVED**: Zero public IPv4 allocations. |
| **EBS Storage** | 5 instances x 20GB = 100GB GP3 | **~$5.60 / month** (Free tier max is 30GB total across account) | **MEDIUM**: 100GB exceeds account-wide free tier allowance by 70GB. | **Local Storage**: Docker volumes or local disk storage. |

### Total Estimated AWS Cost Comparison
- **Previous Architecture**: **~$115.00 - $185.00+ / month** (₹9,500 - ₹15,500 / month).
- **Redesigned Architecture**: **₹0.00 / $0.00** (Guaranteed zero AWS charges).

---

## 2. Resource Dependencies & Removal Strategy

```mermaid
flowchart TD
    subgraph Billable_AWS_Components ["Billable Components Removed (Cost: > ₹10,000/mo)"]
        NAT["aws_nat_gateway ($32.40/mo)"]
        EIP["aws_eip ($3.60/mo)"]
        ALB["aws_lb ($16.20/mo + LCU)"]
        RDS["aws_db_instance ($15-$60/mo)"]
        ComputeCluster["5x EC2 Instances ($35-$50/mo)"]
        S3State["S3 + DynamoDB Remote Backend"]
    end

    subgraph Zero_Cost_IaC ["100% Free AWS IaC Concepts (Cost: ₹0)"]
        VPC["aws_vpc ($0.00)"]
        Subnets["aws_subnet ($0.00)"]
        IGW["aws_internet_gateway ($0.00)"]
        RT["aws_route_table ($0.00)"]
        SG["aws_security_group & rules ($0.00)"]
    end

    subgraph Local_DevOps_Stack ["Local Three-Tier Stack (Cost: ₹0)"]
        LocalNginx["Nginx Reverse Proxy (Port 80/8080)"]
        LocalFlask["Gunicorn Flask App (Port 5000)"]
        LocalMySQL["MySQL 8.0 (Port 3306)"]
        LocalAnsible["Ansible Localhost Automation"]
        LocalPuppet["Puppet Baseline Hardening & Drift Tests"]
    end

    Billable_AWS_Components -.->|Replaced By| Zero_Cost_IaC
    Billable_AWS_Components -.->|Replaced By| Local_DevOps_Stack
```

---

## 3. Preserved DevOps Learning Objectives

1. **Infrastructure as Code (Terraform)**: Clean, modularized Terraform definitions for VPC, multi-AZ subnets, route tables, and security groups. `terraform init` and `terraform validate` run cleanly.
2. **Configuration Management (Ansible)**: Ansible playbooks and roles configure Nginx, Flask, and system baseline idempotently without requiring paid cloud servers.
3. **Drift Control & Security (Puppet)**: Puppet manifests enforce SSH baseline, file permissions, firewall rules, and service recovery demonstrations via `puppet apply --noop` and `puppet apply`.
4. **Three-Tier Web Application**: Fully operational Nginx -> Flask Gunicorn -> MySQL stack with live data rendering, `/health` endpoint, and write functionality.
5. **Automated Testing & Evidence**: Complete test suites for drift correction, drift reporting, service recovery, database isolation, and idempotency with zero cloud expense.

