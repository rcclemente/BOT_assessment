# Production Environment Variables
project_name = "devops"
owner        = "DevOps Team"
aws_region   = "ap-southeast-2"

# VPC Configuration - Only CIDR differs per environment
vpc_cidr = "10.2.0.0/16"

# Optional: CloudWatch alarm notifications
alarm_notification_email = ""

additional_tags = {
  CostCenter = "Production"
  Owner      = "DevOps Team"
  Purpose    = "Security-Enhanced Production Environment"
}