module "cloudwatch" {
  source  = "terraform-aws-modules/cloudwatch/aws"
  version = "5.7.1"

  # Log Groups
  create_log_group = var.create_log_group
  log_group_name   = local.log_group_name
  log_group_retention_in_days = var.log_group_retention_in_days
  log_group_kms_key_id        = var.log_group_kms_key_id

  # Log Streams
  create_log_stream = var.create_log_stream
  log_stream_names  = var.log_stream_names

  # Metric Alarms
  create_metric_alarm = var.create_metric_alarm
  metric_alarms       = var.metric_alarms

  # Log Metric Filters
  create_log_metric_filter = var.create_log_metric_filter
  log_metric_filters       = var.log_metric_filters

  # Composite Alarms
  create_composite_alarm = var.create_composite_alarm
  composite_alarms       = var.composite_alarms

  # CIS Alarms
  create_cis_alarms = var.create_cis_alarms
  cis_alarms_config = var.cis_alarms_config

  tags = local.common_tags
}