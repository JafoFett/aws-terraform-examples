# EC2 Instance Outputs

output "instance_id" {
  description = "The ID of the EC2 instance"
  value       = aws_instance.example.id
}

output "instance_arn" {
  description = "The ARN of the EC2 instance"
  value       = aws_instance.example.arn
}

output "instance_state" {
  description = "The state of the instance"
  value       = aws_instance.example.instance_state
}

output "instance_type" {
  description = "The instance type"
  value       = aws_instance.example.instance_type
}

output "availability_zone" {
  description = "The availability zone of the instance"
  value       = aws_instance.example.availability_zone
}

# Network Information
output "public_ip" {
  description = "The public IP address assigned to the instance (if applicable)"
  value       = aws_instance.example.public_ip
}

output "public_dns" {
  description = "The public DNS name assigned to the instance (if applicable)"
  value       = aws_instance.example.public_dns
}

output "private_ip" {
  description = "The private IP address assigned to the instance"
  value       = aws_instance.example.private_ip
}

output "private_dns" {
  description = "The private DNS name assigned to the instance"
  value       = aws_instance.example.private_dns
}

output "subnet_id" {
  description = "The VPC subnet ID where the instance is deployed"
  value       = aws_instance.example.subnet_id
}

output "vpc_id" {
  description = "The VPC ID where the instance is deployed"
  value       = local.vpc_id
}

# Security
output "security_group_id" {
  description = "The ID of the security group attached to the instance"
  value       = aws_security_group.instance.id
}

output "key_name" {
  description = "The key name of the instance"
  value       = aws_instance.example.key_name
}

# IAM
output "iam_role_name" {
  description = "The name of the IAM role attached to the instance (if created)"
  value       = var.create_iam_role ? aws_iam_role.instance[0].name : null
}

output "iam_role_arn" {
  description = "The ARN of the IAM role attached to the instance (if created)"
  value       = var.create_iam_role ? aws_iam_role.instance[0].arn : null
}

output "instance_profile_name" {
  description = "The name of the instance profile"
  value       = var.create_iam_role ? aws_iam_instance_profile.instance[0].name : null
}

# AMI Information
output "ami_id" {
  description = "The AMI ID used to launch the instance"
  value       = aws_instance.example.ami
}

# Monitoring
output "monitoring_enabled" {
  description = "Whether detailed monitoring is enabled"
  value       = aws_instance.example.monitoring
}

output "cpu_alarm_arn" {
  description = "The ARN of the CPU utilization CloudWatch alarm"
  value       = aws_cloudwatch_metric_alarm.cpu_high.arn
}

output "status_check_alarm_arn" {
  description = "The ARN of the status check CloudWatch alarm"
  value       = aws_cloudwatch_metric_alarm.status_check.arn
}

# Connection Strings
output "ssh_connection_string" {
  description = "SSH connection string for the instance (requires key pair)"
  value       = var.key_name != "" && aws_instance.example.public_ip != null ? "ssh -i ~/.ssh/${var.key_name}.pem ec2-user@${aws_instance.example.public_ip}" : "No public IP or key pair configured"
}

output "ssm_connection_command" {
  description = "AWS CLI command to connect via Session Manager"
  value       = "aws ssm start-session --target ${aws_instance.example.id}"
}
