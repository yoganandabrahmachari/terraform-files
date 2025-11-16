output "devops_controller_public_ip" {
  description = "Public IP of the DevOps Controller. SSH into this one."
  value       = aws_instance.devops_controller.public_ip
}

output "app_node_public_ip" {
  description = "Public IP for the Chat App Node."
  value       = aws_instance.app_node.public_ip
}

output "app_node_private_ip" {
  description = "Private IP for the Chat App Node for internal communication."
  value       = aws_instance.app_node.private_ip
}

output "nagios_node_public_ip" {
  description = "Public IP for the Nagios Monitoring Node."
  value       = aws_instance.nagios_node.public_ip
}

output "nagios_node_private_ip" {
  description = "Private IP for the Nagios Node for internal communication."
  value       = aws_instance.nagios_node.private_ip
}