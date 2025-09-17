resource "aws_security_group" "rds" {
  count = var.create_security_group ? 1 : 0

  name        = local.security_group_name
  description = "Security group for ${local.db_identifier} RDS instance"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      description = ingress.value.description
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = lookup(ingress.value, "cidr_blocks", [])
      security_groups = lookup(ingress.value, "security_groups", [])
    }
  }

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    local.common_tags,
    {
      Name = local.security_group_name
    }
  )
}

module "rds" {
  source  = "terraform-aws-modules/rds/aws"
  version = "6.12.0"

  identifier = local.db_identifier

  engine            = var.engine
  engine_version    = var.engine_version
  instance_class    = var.instance_class
  allocated_storage = var.allocated_storage
  storage_type      = var.storage_type
  storage_encrypted = var.storage_encrypted
  kms_key_id        = var.kms_key_id

  db_name  = var.db_name
  username = var.username
  password = var.manage_master_user_password ? null : var.password
  manage_master_user_password = var.manage_master_user_password
  port     = var.port

  vpc_security_group_ids = var.create_security_group ? concat([aws_security_group.rds[0].id], var.additional_security_group_ids) : var.additional_security_group_ids

  create_db_subnet_group = var.create_db_subnet_group
  db_subnet_group_name   = var.create_db_subnet_group ? local.db_subnet_group_name : var.db_subnet_group_name
  subnet_ids             = var.subnet_ids

  create_db_parameter_group = var.create_db_parameter_group
  parameter_group_name      = var.create_db_parameter_group ? local.parameter_group_name : var.parameter_group_name
  family                    = var.family
  parameters                = var.parameters

  create_db_option_group = var.create_db_option_group
  option_group_name      = var.create_db_option_group ? local.option_group_name : var.option_group_name
  major_engine_version   = var.major_engine_version
  options                = var.options

  backup_retention_period = var.backup_retention_period
  backup_window          = local.backup_window
  maintenance_window     = local.maintenance_window

  enabled_cloudwatch_logs_exports = var.enabled_cloudwatch_logs_exports
  monitoring_interval             = var.monitoring_interval
  monitoring_role_arn             = var.monitoring_role_arn
  create_monitoring_role          = var.create_monitoring_role
  monitoring_role_name            = local.monitoring_role_name
  monitoring_role_use_name_prefix = false

  performance_insights_enabled = var.performance_insights_enabled
  performance_insights_kms_key_id = var.performance_insights_kms_key_id
  performance_insights_retention_period = var.performance_insights_retention_period

  deletion_protection       = var.deletion_protection
  skip_final_snapshot      = var.skip_final_snapshot
  final_snapshot_identifier_prefix = var.skip_final_snapshot ? null : "${var.environment}-${var.db_name}"

  copy_tags_to_snapshot = true
  delete_automated_backups = var.delete_automated_backups

  tags = local.common_tags
}