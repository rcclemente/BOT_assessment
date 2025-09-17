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
    single_nat_gateway      = local.environment == "dev" ? true : false
    one_nat_gateway_per_az  = local.environment == "production" ? true : false
    create_database_subnets = false
    enable_flow_logs        = true
    enable_vpc_flow_logs = true
  }

  # Security configuration per environment
  security = {
    enable_cloudtrail          = true
    enable_config              = local.environment == "production" ? true : false
    enable_guardduty           = local.environment == "production" ? true : false
    enable_security_hub        = local.environment == "production" ? true : false
    cloudtrail_s3_retention    = local.environment == "production" ? 365 : 90
    enable_s3_encryption       = true
    enable_ebs_encryption      = true
    enable_rds_encryption      = true
    enable_secrets_manager     = true
    enable_cloudwatch_alarms   = true
    cloudwatch_log_retention   = local.environment == "production" ? 90 : 30
    kms_deletion_window        = local.environment == "production" ? 30 : 7
    s3_versioning              = true
    s3_glacier_transition_days = local.environment == "production" ? 90 : 60
    s3_expiration_days         = local.environment == "production" ? 365 : 180
  }

  # EC2 configuration per environment
  ec2 = {
    instance_type  = local.environment == "production" ? "t3.small" : "t3.micro"
    instance_count = local.environment == "production" ? 2 : 1
  }

  common_tags = merge(
    var.additional_tags,
    {
      Project     = var.project_name
      Environment = local.environment
      ManagedBy   = "terraform"
      Task        = "task2-security"
      Owner       = var.owner
      Workspace   = terraform.workspace
      Security    = "enhanced"
    }
  )

  # Naming conventions
  name_prefix = "${var.project_name}-${local.environment}"

  # VPC Configuration
  availability_zones = slice(data.aws_availability_zones.available.names, 0, min(local.vpc.max_azs, length(data.aws_availability_zones.available.names)))

  # Subnet CIDR blocks
  public_subnet_cidrs = [
    for i, az in local.availability_zones :
    cidrsubnet(var.vpc_cidr, 8, i + 1)
  ]

  private_subnet_cidrs = [
    for i, az in local.availability_zones :
    cidrsubnet(var.vpc_cidr, 8, i + 101)
  ]

  # Security Group Rules
  ec2_ingress_rules = [
    {
      description = "HTTPS from VPC"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = [var.vpc_cidr]
    },
  ]

  # S3 bucket naming
  s3_bucket_prefix = "${local.name_prefix}-security"
}

