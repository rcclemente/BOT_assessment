# Environment Information
output "environment" {
  description = "Environment name derived from workspace"
  value       = local.environment
}

output "workspace" {
  description = "Current Terraform workspace"
  value       = terraform.workspace
}

# VPC Outputs
output "vpc" {
  description = "VPC information"
  value = {
    id                      = module.vpc.vpc_id
    arn                     = module.vpc.vpc_arn
    cidr_block              = module.vpc.vpc_cidr_block
    public_subnets          = module.vpc.public_subnets
    private_subnets         = module.vpc.private_subnets
    database_subnets        = module.vpc.database_subnets
    internet_gateway_id     = module.vpc.internet_gateway_id
    nat_gateway_ids         = module.vpc.nat_gateway_ids
    database_subnet_group   = module.vpc.database_subnet_group
    database_subnet_group_name = module.vpc.database_subnet_group_name
    availability_zones      = module.vpc.availability_zones
  }
}

# EC2 Outputs
output "ec2" {
  description = "EC2 instance information"
  value = {
    instance_ids       = module.ec2.instance_ids
    private_ips        = module.ec2.instance_private_ips
    private_dns        = module.ec2.instance_private_dns
    public_dns         = module.ec2.instance_public_dns
    security_group_id  = module.ec2.security_group_id
    iam_role_arn       = module.ec2.iam_role_arn
  }
}

# RDS Outputs
output "rds" {
  description = "RDS instance information"
  value = {
    endpoint          = module.rds.db_instance_endpoint
    port              = module.rds.db_instance_port
    database_name     = module.rds.db_instance_name
    security_group_id = module.rds.security_group_id
    subnet_group_name = module.rds.db_subnet_group_id
  }
}