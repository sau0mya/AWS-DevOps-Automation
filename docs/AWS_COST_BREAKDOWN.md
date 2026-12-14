# AWS Cost & Credit Breakdown (Two-Instance Architecture)

This document provides a realistic, transparent breakdown of all costs associated with running this two-instance architecture on an AWS personal account with credits.

---

## 1. Cost Components for Two EC2 Instances

| AWS Component | Specifications | Hourly Cost (USD) | Monthly Cost (USD) (if run 24/7) | Explanation & Notes |
|---------------|----------------|-------------------|----------------------------------|---------------------|
| **Management Server Compute** | `t3.micro` (1 vCPU, 1 GB RAM, us-east-1) | ~$0.0104 / hour | ~$7.49 / month | Eligible for AWS Free Tier (750 hours/mo for first 12 months) or deducted from AWS credits. |
| **Application Server Compute** | `t3.micro` (1 vCPU, 1 GB RAM, us-east-1) | ~$0.0104 / hour | ~$7.49 / month | Second instance runs concurrently; covered by AWS credits. |
| **Public IPv4 Addresses** | 2 IPv4 addresses (1 per instance) | **$0.0100 / hour** ($0.005/hr each) | **~$7.20 / month** | **Mandatory AWS Fee**: Since February 1, 2024, AWS charges $0.005/hr for *every* public IPv4 address, even when attached to running instances. Deducted from credits. |
| **EBS Storage** | 16 GB GP3 total (8 GB per instance) | Included in storage rate | ~$1.28 / month ($0.08/GB-mo) | Standard GP3 volume. Well within the 30 GB Free Tier allowance or deducted from credits. |
| **Data Transfer Out** | First 100 GB / month | **$0.00** | **$0.00** | AWS provides 100 GB of free outbound data transfer each month to the internet. |
| **VPC, Subnet, Route Table, IGW** | 1 VPC, 1 public subnet, 1 IGW | **$0.00** | **$0.00** | Standard VPC networking and Internet Gateways have zero hourly charges on AWS. |

---

## 2. Summary: Burn Rate & Credit Consumption

### If run continuously 24/7:
- **Total Hourly Cost**: **~$0.0308 / hour** (approx. ₹2.50 / hour)
- **Total Monthly Cost**: **~$23.46 / month** (deducted from AWS credits)

### Recommended Practice for College Viva & Demonstration:
You do **NOT** need to keep instances running 24/7!
- **Setup & Practice Demo**: ~2 hours runtime = **$0.06 total** (~₹5.00)
- **Final College Viva Presentation**: ~1 hour runtime = **$0.03 total** (~₹2.50)
- **Total Credit Usage for the entire project**: **< $0.15** (under ₹15 of AWS credits).

When you finish your viva or demonstration, simply run:
```bash
cd terraform
terraform destroy -auto-approve
```
This terminates both instances and eliminates any further credit deduction!

---

## 3. Why This is Safe for Your Account
1. **Zero High-Cost Traps**:
   - No NAT Gateway ($32.40/mo avoided).
   - No Application Load Balancer ($16.20/mo avoided).
   - No RDS MySQL ($15–$60/mo avoided).
   - No Elastic IPs ($0.005/hr idle charges avoided).
2. **Minimal Storage**:
   - Only 8 GB per instance (16 GB total), well below the 30 GB AWS EBS threshold.
3. **Local State**:
   - `terraform.tfstate` is saved locally on your machine, generating zero S3 or DynamoDB API fees.

