# Input Variables for 2-Instance DevOps Project
variable "aws_region" {
  description = "AWS Region to deploy resources (e.g., us-east-1)"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name tag prefix"
  type        = string
  default     = "devops-project"
}

variable "instance_type" {
  description = "EC2 instance type for both servers (t3.micro or t2.micro, eligible for credit/free tier)"
  type        = string
  default     = "t3.micro"
}

variable "ssh_public_key" {
  description = "SSH public key string for EC2 access (e.g. contents of ~/.ssh/id_rsa.pub or devops_key.pub)"
  type        = string
  default     = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCbeginnerDevOpsPublicKeyPlaceholder user@college"
}

variable "admin_cidr" {
  description = "CIDR allowed to SSH into the Management Server (0.0.0.0/0 or your specific IP)"
  type        = string
  default     = "0.0.0.0/0"
}

