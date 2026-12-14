output "management_public_ip" {
  description = "Public IP address of the Management Control Server"
  value       = aws_instance.management.public_ip
}

output "management_private_ip" {
  description = "Private IP address of the Management Control Server"
  value       = aws_instance.management.private_ip
}

output "application_public_ip" {
  description = "Public IP address of the Application Server"
  value       = aws_instance.application.public_ip
}

output "application_private_ip" {
  description = "Private IP address of the Application Server"
  value       = aws_instance.application.private_ip
}

output "website_url" {
  description = "Public URL to access the deployed website in browser"
  value       = "http://${aws_instance.application.public_ip}"
}

output "ssh_to_management" {
  description = "Command to SSH into Management Server"
  value       = "ssh -i ~/.ssh/devops_key ubuntu@${aws_instance.management.public_ip}"
}

output "ssh_to_application" {
  description = "Command to SSH into Application Server"
  value       = "ssh -i ~/.ssh/devops_key ubuntu@${aws_instance.application.public_ip}"
}

