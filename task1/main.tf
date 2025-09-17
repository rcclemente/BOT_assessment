# VPC Module
module "vpc" {
  source = "../modules/vpc"

  project_name       = var.project_name
  environment        = local.environment
  region             = var.aws_region
  vpc_cidr           = var.vpc_cidr
  availability_zones = local.availability_zones
  max_azs            = local.vpc.max_azs

  enable_nat_gateway     = local.vpc.enable_nat_gateway
  single_nat_gateway     = local.vpc.single_nat_gateway
  one_nat_gateway_per_az = local.vpc.one_nat_gateway_per_az

  create_database_subnets = local.vpc.create_database_subnets
  enable_flow_logs        = local.vpc.enable_flow_logs

  tags = local.common_tags
}

# EC2 Module
module "ec2" {
  source = "../modules/ec2"

  project_name = var.project_name
  environment  = local.environment
  region       = var.aws_region

  instance_name_suffix = "web"
  instance_count       = 1
  instance_type        = "t3.micro"
  key_name             = ""

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  create_security_group = true
  ingress_rules         = local.web_ingress_rules

  associate_public_ip_address = false
  monitoring                  = true

  create_iam_instance_profile = true
  iam_policy_arns             = ["arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"]

  root_volume_type      = "gp3"
  root_volume_size      = 20
  root_volume_encrypted = true

  tags = local.common_tags

  depends_on = [module.vpc]
}

# RDS Module
module "rds" {
  source = "../modules/rds"

  project_name = var.project_name
  environment  = local.environment
  region       = var.aws_region

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.database_subnets

  engine         = "mysql"
  engine_version = "8.0"
  instance_class = "db.t3.micro"

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = "appdb"
  username = "admin"

  # password managed via secrets manager
  manage_master_user_password = true
  port                        = 3306

  create_security_group = true
  ingress_rules = [
    {
      description     = "MySQL from EC2"
      from_port       = 3306
      to_port         = 3306
      protocol        = "tcp"
      security_groups = [module.ec2.security_group_id]
    }
  ]

  family               = "mysql8.0"
  major_engine_version = "8.0"

  backup_retention_period = 7
  backup_window           = "03:00-04:00"
  maintenance_window      = "sun:04:00-sun:05:00"

  enabled_cloudwatch_logs_exports = ["error", "general", "slowquery"]
  monitoring_interval             = 60
  create_monitoring_role          = true

  performance_insights_enabled = false
  deletion_protection          = false
  skip_final_snapshot          = true

  tags = local.common_tags

  depends_on = [module.vpc, module.ec2]
}

