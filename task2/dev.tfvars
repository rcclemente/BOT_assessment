# Development Environment Variables
project_name = "devops"
owner        = "DevOps Team"
aws_region   = "us-west-1"

# VPC Configuration - Only CIDR differs per environment
vpc_cidr = "10.0.0.0/16"

# Optional: CloudWatch alarm notifications
alarm_notification_email = ""

additional_tags = {
  CostCenter = "Development"
  Owner      = "DevOps Team"
  Purpose    = "Security-Enhanced Development Environment"
}
