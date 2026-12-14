# Automated AWS DevOps Project (Two-Instance Architecture)

A streamlined, beginner-friendly, real-world DevOps project designed for clarity, practical demonstration, and college viva presentation.

Built **strictly** using: **AWS EC2 &bull; Terraform &bull; Ansible &bull; Nginx &bull; Git/GitHub**.

---

## 1. Project Architecture

The architecture consists of exactly **two EC2 instances** communicating inside a secure AWS VPC:

```mermaid
flowchart LR
    subgraph Developer_Machine ["1. Developer / Admin"]
        Dev["Git / Terminal\nSSH Key"]
    end

    subgraph AWS_Cloud ["2. AWS Cloud (VPC: 10.0.0.0/16)"]
        subgraph Mgmt_Server ["Instance 1: Management Server"]
            ControlNode["Control Node\n(Ubuntu 22.04 LTS)\n• Terraform\n• Ansible"]
        end

        subgraph App_Server ["Instance 2: Application Server"]
            ManagedNode["Managed Node\n(Ubuntu 22.04 LTS)\n• Nginx Web Server\n• Static Web App"]
        end
    end

    subgraph Users ["3. Public Internet"]
        Browser["User Browser\nhttp://APP_PUBLIC_IP"]
    end

    Dev -->|SSH :22| ControlNode
    ControlNode -->|Ansible Automation via SSH :22| ManagedNode
    Browser -->|HTTP :80| ManagedNode
```

### Instance Roles:
1. **Management Server (Control Node)**:
   - Holds our automation code (Terraform and Ansible).
   - Manages and configures the Application Server remotely over SSH.
2. **Application Server (Managed Node)**:
   - Configured automatically by Ansible.
   - Runs the **Nginx** web server as a systemd service.
   - Serves the project website publicly on **HTTP Port 80**.

---

## 2. Technologies Used & Why

| Technology | Role in Project | Why We Chose It |
|------------|-----------------|-----------------|
| **AWS EC2** | Cloud Virtual Servers | Industry-standard cloud computing service to run our Linux servers. |
| **Terraform** | Infrastructure as Code (IaC) | Declaratively defines, provisions, and manages our AWS VPC, Security Groups, Key Pair, and EC2 instances. |
| **Ansible** | Configuration Management | Agentless automation tool that installs Nginx, configures services, and deploys our website over SSH. |
| **Nginx** | Web Server | Lightweight, high-performance web server that serves web pages on Port 80. |
| **Git / GitHub** | Version Control | Tracks infrastructure code changes and enables reproducible deployments. |

> **Components Completely Removed for Simplicity & Zero Cloud Bloat**:
> - ❌ No Docker or Docker Compose (runs natively on Ubuntu systemd).
> - ❌ No MySQL or RDS (no heavy databases to manage or pay for).
> - ❌ No Puppet Server or Agent (Ansible is simpler and agentless).
> - ❌ No NAT Gateway or Application Load Balancers (avoids ~$50/month in cloud fees).
> - ❌ No complex multi-tier VPC subnets (1 clean public subnet).
> - ❌ No remote S3 / DynamoDB state (uses simple local `terraform.tfstate`).

---

## 3. Project Directory Structure

```
devops-project/
├── terraform/                      # Infrastructure as Code
│   ├── main.tf                     # 2 EC2 instances, security groups, VPC, key pair
│   ├── variables.tf                # Region, instance type (t3.micro), project name
│   ├── outputs.tf                  # Management IP, Application IP, website URL
│   ├── terraform.tfvars.example    # Public template for variables
│   └── terraform.tfvars            # Local variable values (git-ignored)
│
├── ansible/                        # Configuration Management
│   ├── ansible.cfg                 # Ansible defaults (disables host key checking)
│   ├── inventory.ini               # Target Application Server IP & SSH user
│   └── playbook.yml                # Playbook: updates apt, installs Nginx, deploys website
│
├── website/                        # Application Source Code
│   ├── index.html                  # Professional DevOps dashboard website
│   └── style.css                   # Responsive CSS styling
│
├── scripts/                        # Automation & Helper Scripts
│   ├── deploy.sh                   # 1-Click script: runs Terraform apply then Ansible playbook
│   ├── test_website.sh             # Tests HTTP 200 availability from the Application Server
│   └── destroy.sh                  # Graceful teardown script to save AWS credits
│
├── docs/                           # Documentation & Viva Prep
│   ├── VIVA_QUESTIONS.md           # Comprehensive Viva Q&A for professors & examiners
│   └── AWS_COST_BREAKDOWN.md       # Exact AWS credit and pricing analysis
│
├── archive_legacy/                 # Archived complex components (Puppet, Docker, RDS)
├── .gitignore                      # Prevents committing *.tfstate, *.pem, *.key, secrets
└── README.md                       # This file
```

---

## 4. AWS Cost & Credit Transparency

If you run this project using **AWS Credits** on your account:
- **Compute (2x `t3.micro` instances)**: ~$0.0208 / hour total (~₹1.70 / hour).
- **Public IPv4 Addresses (2 addresses)**: $0.0100 / hour total (~₹0.80 / hour) *(AWS standard IPv4 fee)*.
- **EBS Storage (2x 8 GB gp3)**: ~$1.28 / month (well within the 30 GB Free Tier).
- **Total Burn Rate while running**: **~$0.0308 / hour** (approx. **₹2.50 per hour**).

> [!TIP]
> **Best Practice for College Students**:
> Only spin up the instances when practicing or demonstrating to your professor. A typical 2-hour viva demonstration will consume **less than $0.07 (under ₹6)** of your AWS credits! Run `./scripts/destroy.sh` as soon as you finish your demonstration to terminate all resources.

---

## 5. Step-by-Step Setup & Deployment Guide

### Prerequisites
1. **AWS CLI** installed and configured (`aws configure` with your Access Key & Secret Key).
2. **Terraform** (`v1.5+`) installed.
3. **Ansible** installed (on Linux / WSL / macOS / Management Server).
4. An SSH key pair generated on your machine:
   ```bash
   ssh-keygen -t rsa -b 2048 -f ~/.ssh/devops_key -N ""
   ```

---

### Step 1: Provision Infrastructure with Terraform

```bash
cd terraform

# 1. Initialize Terraform (downloads AWS provider plugin)
terraform init

# 2. Review the execution plan (shows 2 EC2 instances, VPC, security groups)
terraform plan

# 3. Apply and provision on AWS
terraform apply
```

Upon completion, Terraform outputs:
```text
management_public_ip  = "54.210.10.20"
application_public_ip = "3.85.45.60"
website_url           = "http://3.85.45.60"
```

---

### Step 2: Configure Application Server with Ansible

Update `ansible/inventory.ini` with the `application_public_ip` output by Terraform:
```ini
[app_servers]
app-server ansible_host=3.85.45.60 ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/devops_key
```

Run the playbook to install Nginx and deploy the website:
```bash
cd ../ansible

# Execute the playbook
ansible-playbook -i inventory.ini playbook.yml
```

Ansible will:
1. Connect to the Application Server over SSH.
2. Update the system package cache (`apt update`).
3. Install the **Nginx** web server (`apt install nginx`).
4. Ensure the Nginx systemd service is started and enabled at boot.
5. Deploy `website/index.html` and `website/style.css` into `/var/www/html/`.
6. Verify that Nginx responds with HTTP status `200 OK`.

---

### Step 3: Verify the Live Website

1. Open your web browser and navigate to:
   ```text
   http://<APPLICATION_PUBLIC_IP>
   ```
2. Or test via terminal:
   ```bash
   cd ../scripts
   ./test_website.sh <APPLICATION_PUBLIC_IP>
   ```
*(You will see the responsive DevOps dashboard confirming your live AWS deployment!)*

---

### Step 4: Tear Down Infrastructure (Save Credits)

When your presentation is over, destroy the EC2 instances to stop credit consumption:
```bash
cd scripts
./destroy.sh
```
*(Or run `terraform destroy -auto-approve` inside `terraform/`)*.

---

## 6. How to Explain This Project in a Viva

- **Architecture**: Two instances. Management Server acts as the central control plane; Application Server serves public web traffic.
- **Why Terraform?**: Used for **Provisioning**. It creates the virtual hardware (VPC, Security Groups, EC2 instances).
- **Why Ansible?**: Used for **Configuration Management**. Once instances exist, Ansible connects via SSH to install packages, configure system services, and deploy files without needing agents.
- **Why Nginx?**: Lightweight, asynchronous web server listening on port 80, managed by systemd.
- **Security**: Strict security groups — HTTP (80) open to the world; SSH (22) restricted.

For full questions and model answers, read [docs/VIVA_QUESTIONS.md](file:///c:/Users/saumy/Downloads/Devops-AWS%20Project/docs/VIVA_QUESTIONS.md).
