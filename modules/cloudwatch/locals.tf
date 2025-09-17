locals {
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "cloudwatch"
    }
  )

  log_group_name = var.log_group_name != "" ? var.log_group_name : "/aws/cloudwatch/${var.project_name}-${var.environment}"

  metric_alarm_name_prefix = var.alarm_name_prefix != "" ? var.alarm_name_prefix : "${var.project_name}-${var.environment}"
}