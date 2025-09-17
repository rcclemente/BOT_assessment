output "log_group_name" {
  description = "Name of the log group"
  value       = module.cloudwatch.log_group_name
}

output "log_group_arn" {
  description = "The Amazon Resource Name (ARN) specifying the log group"
  value       = module.cloudwatch.log_group_arn
}

output "log_streams" {
  description = "Map of log streams created and their attributes"
  value       = module.cloudwatch.log_streams
}

output "metric_alarms" {
  description = "Map of metric alarms created and their attributes"
  value       = module.cloudwatch.metric_alarms
}

output "log_metric_filters" {
  description = "Map of log metric filters created and their attributes"
  value       = module.cloudwatch.log_metric_filters
}

output "composite_alarms" {
  description = "Map of composite alarms created and their attributes"
  value       = module.cloudwatch.composite_alarms
}

output "cis_alarms" {
  description = "Map of CIS alarms created and their attributes"
  value       = module.cloudwatch.cis_alarms
}