# Production Environment Variables
project_name = "devops"
owner        = "DevOps Team"
aws_region   = "ap-southeast-2"

# VPC Configuration - Only CIDR differs per environment
vpc_cidr = "10.2.0.0/16"

additional_tags = {
  CostCenter  = "Production"
  Owner       = "DevOps Team"
  Purpose     = "Production Environment"
  Criticality = "High"
  Backup      = "Required"
}

