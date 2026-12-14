#!/usr/bin/env bash
# =============================================================================
# Automated Deployment Script: Terraform Provisioning -> Ansible Deployment
# =============================================================================
set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo -e "${BLUE}======================================================================${NC}"
echo -e "${BLUE}   STARTING AUTOMATED TWO-INSTANCE AWS DEPLOYMENT                     ${NC}"
echo -e "${BLUE}======================================================================${NC}"

# Step 1: Terraform Provisioning
echo -e "\n${YELLOW}[Step 1/3] Running Terraform to provision EC2 instances...${NC}"
cd "${PROJECT_ROOT}/terraform"
terraform init
terraform apply -auto-approve

# Extract IP addresses
APP_IP=$(terraform output -raw application_public_ip)
MGMT_IP=$(terraform output -raw management_public_ip)
WEBSITE_URL=$(terraform output -raw website_url)

echo -e "\n${GREEN}[Terraform Outputs Captured]:${NC}"
echo "Management Server Public IP: ${MGMT_IP}"
echo "Application Server Public IP: ${APP_IP}"
echo "Target Website URL: ${WEBSITE_URL}"

# Step 2: Update Ansible Inventory with live IP
echo -e "\n${YELLOW}[Step 2/3] Updating Ansible inventory with Application IP: ${APP_IP}...${NC}"
cat <<EOF > "${PROJECT_ROOT}/ansible/inventory.ini"
[app_servers]
app-server ansible_host=${APP_IP} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/devops_key

[app_servers:vars]
ansible_python_interpreter=/usr/bin/python3
EOF

# Wait for EC2 SSH initialization
echo -e "\n${YELLOW}Waiting 30 seconds for AWS EC2 SSH daemon to finish booting...${NC}"
sleep 30

# Step 3: Run Ansible Playbook
echo -e "\n${YELLOW}[Step 3/3] Running Ansible playbook to configure Nginx & deploy website...${NC}"
cd "${PROJECT_ROOT}/ansible"
ansible-playbook -i inventory.ini playbook.yml

echo -e "\n${BLUE}======================================================================${NC}"
echo -e "${GREEN}   DEPLOYMENT COMPLETED SUCCESSFULLY!                                 ${NC}"
echo -e "${GREEN}   Open your browser and visit: ${WEBSITE_URL}                       ${NC}"
echo -e "${BLUE}======================================================================${NC}"

