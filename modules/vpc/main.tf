module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.0.1"

  name = local.vpc_name
  cidr = var.vpc_cidr

  azs              = slice(local.availability_zones, 0, min(var.max_azs, length(local.availability_zones)))
  public_subnets   = local.public_subnet_cidrs
  private_subnets  = local.private_subnet_cidrs
  database_subnets = var.create_database_subnets ? local.database_subnet_cidrs : []

  enable_nat_gateway     = var.enable_nat_gateway
  single_nat_gateway     = var.single_nat_gateway
  one_nat_gateway_per_az = var.one_nat_gateway_per_az

  enable_dns_hostnames = true
  enable_dns_support   = true

  enable_flow_log                      = var.enable_flow_logs
  create_flow_log_cloudwatch_iam_role  = var.enable_flow_logs
  create_flow_log_cloudwatch_log_group = var.enable_flow_logs
  flow_log_cloudwatch_log_group_name_prefix = "/aws/vpc/flowlogs/"
  flow_log_cloudwatch_log_group_retention_in_days = var.flow_logs_retention_days

  create_database_subnet_group = var.create_database_subnets

  manage_default_network_acl    = true
  manage_default_route_table    = true
  manage_default_security_group = true

  default_security_group_egress = [
    {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = "0.0.0.0/0"
    }
  ]

  default_security_group_ingress = []

  public_subnet_tags = {
    Type = "public"
  }

  private_subnet_tags = {
    Type = "private"
  }

  database_subnet_tags = {
    Type = "database"
  }

  tags = local.common_tags
}