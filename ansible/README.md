# Ansible Configuration Management

This directory orchestrates the automated provisioning and deployment across all tiers:
- **`roles/common`**: Updates system packages, installs utilities, maps `puppet.internal` in `/etc/hosts`.
- **`roles/puppet_server`**: Deploys Puppet Server 7 on Ubuntu 22.04 with optimized memory settings (1GB heap for `t3.small`), autosign rules, and directory trees.
- **`roles/flask_app`**: Creates system user `flaskapp`, sets up Python 3 venv, deploys Flask source code, templates `.env`, and enables systemd service running Gunicorn on port 5000.
- **`roles/nginx`**: Configures upstream load balancing to all Flask app instances, handles `/health`, and runs Nginx on port 80.
- **`roles/puppet_agent`**: Installs `puppet-agent`, sets 5-minute run interval, and registers with Puppet Server.

---

## Dynamic Inventory Execution

Ansible uses the `amazon.aws.aws_ec2` plugin to automatically discover EC2 instances based on tags (`Project=devops-aws`):

```bash
cd ansible

# Check discovered hosts
ansible-inventory -i inventory/aws_ec2.yml --graph

# Run the master playbook
ansible-playbook -i inventory/aws_ec2.yml site.yml
```

### Passing Database & Jump Host Overrides
If running outside AWS without IAM instance profiles:
```bash
ansible-playbook -i inventory/aws_ec2.yml site.yml \
  -e "bastion_ip=<MGMT_PUBLIC_IP>" \
  -e "rds_endpoint_address=<RDS_ENDPOINT_HOSTNAME>" \
  -e "rds_db_password=<YOUR_DB_PASSWORD>"
```

### Static Inventory Fallback
If you prefer testing with static IPs:
```bash
ansible-playbook -i inventory/hosts.ini.example site.yml
```

