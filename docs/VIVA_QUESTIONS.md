# College Viva & Technical Interview Preparation Guide

This guide contains the most common viva questions, architectural concepts, and model answers for your DevOps project presentation.

---

## Section 1: Project Overview & Architecture

### Q1: Can you give a 1-minute elevator pitch of your DevOps project?
> **Answer**: 
> "Our project implements an automated, two-instance cloud infrastructure on AWS using modern DevOps practices. We use **Terraform** as our Infrastructure as Code (IaC) tool to provision two AWS EC2 instances inside a custom VPC with strict security groups. 
> The first instance acts as a **Management Control Node**, while the second instance is our **Application Server**. 
> We then use **Ansible** as our configuration management tool to connect to the Application Server over SSH, install the **Nginx** web server, configure systemd services, and deploy our web application automatically. The entire workflow is declarative, automated, and idempotent."

---

### Q2: Why did you choose a Two-Instance Architecture?
> **Answer**: 
> "In professional enterprise DevOps, production servers are never configured manually by developers. Instead, operations teams use a **Dedicated Control/Bastion Node** (our Management Server) to manage infrastructure remotely. 
> Having a separate Management Server and Application Server demonstrates:
> 1. **Separation of Concerns**: The machine serving public web traffic is separated from the machine holding administrative automation tools.
> 2. **Master-Node Pattern**: Mirrors real-world Ansible control node and managed host topology.
> 3. **Cost Efficiency**: It is the minimal architecture that realistically demonstrates end-to-end automation without unnecessary cloud bloat."

---

## Section 2: Infrastructure as Code (Terraform)

### Q3: What is Infrastructure as Code (IaC) and why use Terraform instead of AWS Console?
> **Answer**: 
> - **IaC** is the practice of managing and provisioning computing infrastructure through machine-readable definition files rather than physical hardware configuration or interactive web consoles.
> - **Why Terraform over AWS Console (ClickOps)?**:
>   1. **Reproducibility**: We can destroy and recreate the exact same infrastructure in minutes.
>   2. **Version Control**: Infrastructure changes are tracked in Git with commit history and code reviews.
>   3. **Human Error Elimination**: Avoids missed checkboxes or incorrect security group rules.
>   4. **Idempotency**: Running `terraform apply` twice produces no duplicate resources.

---

### Q4: Explain the Terraform Workflow (`init`, `plan`, `apply`, `destroy`).
> **Answer**:
> - `terraform init`: Initializes the working directory, downloads the AWS provider plugin (`hashicorp/aws`), and sets up the local state file.
> - `terraform plan`: Performs a dry-run comparison between the desired state in code and real-world AWS infrastructure, showing exactly what will be added, changed, or destroyed.
> - `terraform apply`: Executes the actions planned to reach the desired state on AWS.
> - `terraform destroy`: Gracefully tears down all resources managed by the state file to avoid unnecessary cloud costs.

---

### Q5: What is the Terraform State File (`terraform.tfstate`)? Why is it important?
> **Answer**:
> "The state file is Terraform's single source of truth. It maps the resources defined in our `.tf` code to their real-world AWS IDs (such as `i-0a1b2c3d` or `vpc-12345`). 
> When we run `terraform plan`, Terraform compares our code with the state file and live AWS APIs to calculate the delta (changes). 
> In this project, we use a **local state backend** (`terraform.tfstate`), keeping state secure and generating zero cloud storage charges."

---

## Section 3: Configuration Management (Ansible)

### Q6: What is Ansible and why is it called "Agentless"?
> **Answer**:
> "Ansible is an open-source IT automation engine used for configuration management, application deployment, and task automation. 
> It is **agentless** because it does not require any custom background daemon or agent software installed on the target machine (unlike Puppet or Chef). It connects over standard **SSH**, uses Python to execute tasks, and cleans up after execution."

---

### Q7: What is Idempotency in Ansible? Can you give an example?
> **Answer**:
> - **Idempotency** means an operation can be applied multiple times without changing the result beyond the initial application.
> - **Example**: In our playbook:
>   ```yaml
>   - name: Install Nginx
>     apt:
>       name: nginx
>       state: present
>   ```
>   - On the 1st run: Nginx is installed (`changed: true`).
>   - On the 2nd run: Ansible checks if Nginx is already installed; seeing it is present, it does nothing (`ok: true`, `changed: false`).

---

### Q8: What are Handlers in Ansible and when do they run?
> **Answer**:
> "Handlers are special tasks that only execute when notified by another task that has reported a change (`changed: true`). 
> In our project, the handler `Restart Nginx` only triggers if our website files (`index.html` or `style.css`) are modified. If the files did not change, Nginx is not restarted, preventing unnecessary web server downtime."

---

## Section 4: AWS Networking & Security

### Q9: How do Security Groups work in AWS? How did you configure them?
> **Answer**:
> "A Security Group acts as a virtual stateful firewall that controls inbound and outbound traffic at the EC2 instance level.
> In our project, we configured:
> 1. **Management Security Group**:
>    - Inbound: Port 22 (SSH) from our administrator IP.
>    - Outbound: All traffic allowed (to download packages and SSH to the App Server).
> 2. **Application Security Group**:
>    - Inbound: Port 80 (HTTP) from `0.0.0.0/0` (so any user can view the website in a browser).
>    - Inbound: Port 22 (SSH) allowed from the Management Security Group for automation."

---

### Q10: What is the difference between a Public and Private IP in EC2?
> **Answer**:
> - **Public IP**: Globally routable on the public internet, assigned from AWS's pool. Used by web browsers to reach our Nginx website.
> - **Private IP**: Internal IP address allocated from our VPC subnet (`10.0.1.0/24`), reachable only within the VPC or via VPN/jump host.

---

## Section 5: Web Server (Nginx) & Deployment

### Q11: What is Nginx and why is it used?
> **Answer**:
> "Nginx is an asynchronous, event-driven web server and reverse proxy. It handles thousands of concurrent connections with low memory usage. 
> In our project, Nginx serves our static web files from `/var/www/html/` on port 80 and is managed by `systemd` to ensure it restarts automatically if the server reboots."

---

### Q12: How would you scale this architecture in a commercial production environment?
> **Answer**:
> "To take this to enterprise production scale, we would:
> 1. Put the Application Server behind an **Application Load Balancer (ALB)** across multiple Availability Zones.
> 2. Place EC2 instances inside **Auto Scaling Groups (ASG)** to scale out during traffic spikes.
> 3. Store the website assets in **Amazon S3** distributed globally via **CloudFront CDN**.
> 4. Move Terraform state to an **S3 bucket with DynamoDB state locking** for team collaboration.
> 5. Integrate a **CI/CD pipeline** (GitHub Actions) to automatically trigger Terraform and Ansible upon git push."

