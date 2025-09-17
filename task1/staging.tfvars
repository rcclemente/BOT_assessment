# Staging Environment Variables
project_name = "devops"
owner        = "DevOps Team"
aws_region   = "ap-southeast-2"

# VPC Configuration - Only CIDR differs per environment
vpc_cidr = "10.1.0.0/16"

additional_tags = {
  CostCenter = "Staging"
  Owner      = "DevOps Team"
  Purpose    = "Staging Environment"
}

