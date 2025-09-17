locals {
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "rds"
    }
  )

  db_identifier = "${var.project_name}-${var.environment}-${var.db_name}"

  security_group_name = "${var.project_name}-${var.environment}-rds-sg"

  db_subnet_group_name = "${var.project_name}-${var.environment}-db-subnet-group"

  parameter_group_name = "${var.project_name}-${var.environment}-${var.engine}-params"

  option_group_name = var.engine == "mysql" ? "${var.project_name}-${var.environment}-mysql-options" : null

  backup_window      = var.backup_window
  maintenance_window = var.maintenance_window

  monitoring_role_name = coalesce(var.monitoring_role_name, "${var.project_name}-${var.environment}-rds-monitoring")
}