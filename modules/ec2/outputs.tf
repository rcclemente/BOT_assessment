output "instance_ids" {
  description = "List of EC2 instance IDs"
  value       = module.ec2_instance[*].id
}

output "instance_arns" {
  description = "List of EC2 instance ARNs"
  value       = module.ec2_instance[*].arn
}

output "instance_public_ips" {
  description = "List of public IP addresses assigned to the instances"
  value       = module.ec2_instance[*].public_ip
}

output "instance_private_ips" {
  description = "List of private IP addresses assigned to the instances"
  value       = module.ec2_instance[*].private_ip
}

output "instance_public_dns" {
  description = "List of public DNS names assigned to the instances"
  value       = module.ec2_instance[*].public_dns
}

output "instance_private_dns" {
  description = "List of private DNS names assigned to the instances"
  value       = module.ec2_instance[*].private_dns
}

output "security_group_id" {
  description = "ID of the security group"
  value       = var.create_security_group ? aws_security_group.ec2[0].id : null
}

output "security_group_arn" {
  description = "ARN of the security group"
  value       = var.create_security_group ? aws_security_group.ec2[0].arn : null
}

output "iam_role_name" {
  description = "Name of the IAM role"
  value       = var.create_iam_instance_profile ? aws_iam_role.ec2[0].name : null
}

output "iam_role_arn" {
  description = "ARN of the IAM role"
  value       = var.create_iam_instance_profile ? aws_iam_role.ec2[0].arn : null
}

output "iam_instance_profile_name" {
  description = "Name of the IAM instance profile"
  value       = var.create_iam_instance_profile ? aws_iam_instance_profile.ec2[0].name : null
}

output "iam_instance_profile_arn" {
  description = "ARN of the IAM instance profile"
  value       = var.create_iam_instance_profile ? aws_iam_instance_profile.ec2[0].arn : null
}

output "root_block_device" {
  description = "Root block device information"
  value       = module.ec2_instance[*].root_block_device
}

output "ebs_block_device" {
  description = "EBS block device information"
  value       = module.ec2_instance[*].ebs_block_device
}