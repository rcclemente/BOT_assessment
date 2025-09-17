locals {
  # Environment from workspace with validation
  environment = contains(["dev", "staging", "production"], terraform.workspace) ? terraform.workspace : "dev"

  # Account configuration per environment
  account_config = {
    dev = {
      account_id = "111111111111" # Replace with actual dev account ID
      role_arn   = "arn:aws:iam::111111111111:role/TerraformRole"
    }
    staging = {
      account_id = "222222222222" # Replace with actual staging account ID
      role_arn   = "arn:aws:iam::222222222222:role/TerraformRole"
    }
    production = {
      account_id = "333333333333" # Replace with actual production account ID
      role_arn   = "arn:aws:iam::333333333333:role/TerraformRole"
    }
  }

  # Current environment account config
  current_account = local.account_config[local.environment]

  # VPC Constants
  vpc = {
    max_azs                 = 3
    enable_nat_gateway      = true
    single_nat_gateway      = false
    one_nat_gateway_per_az  = true
    create_database_subnets = true
    enable_flow_logs        = true
  }

  common_tags = merge(
    var.additional_tags,
    {
      Project     = var.project_name
      Environment = local.environment
      ManagedBy   = "terraform"
      Task        = "task1"
      Owner       = var.owner
      Workspace   = terraform.workspace
    }
  )

  # Naming conventions
  name_prefix = "${var.project_name}-${local.environment}"

  # VPC Configuration
  availability_zones = slice(data.aws_availability_zones.available.names, 0, local.vpc.max_azs)

  # Subnet CIDR blocks
  public_subnet_cidrs = [
    for i, az in local.availability_zones :
    cidrsubnet(var.vpc_cidr, 8, i + 1)
  ]

  private_subnet_cidrs = [
    for i, az in local.availability_zones :
    cidrsubnet(var.vpc_cidr, 8, i + 101)
  ]

  database_subnet_cidrs = [
    for i, az in local.availability_zones :
    cidrsubnet(var.vpc_cidr, 8, i + 201)
  ]

  # Security Group Rules
  web_ingress_rules = [
    {
      description = "HTTP"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = [var.vpc_cidr]
    },
  ]
}
