variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "log_group_name" {
  description = "Name of the CloudWatch log group. If empty, will be generated"
  type        = string
  default     = ""
}

variable "alarm_name_prefix" {
  description = "Prefix for alarm names. If empty, will be generated"
  type        = string
  default     = ""
}

# Log Group variables
variable "create_log_group" {
  description = "Whether to create a log group"
  type        = bool
  default     = true
}

variable "log_group_retention_in_days" {
  description = "Specifies the number of days you want to retain log events in the specified log group"
  type        = number
  default     = 30
}

variable "log_group_kms_key_id" {
  description = "The ARN of the KMS Key to use when encrypting log data"
  type        = string
  default     = null
}

# Log Stream variables
variable "create_log_stream" {
  description = "Whether to create a log stream"
  type        = bool
  default     = false
}

variable "log_stream_names" {
  description = "Names of log streams to create"
  type        = list(string)
  default     = []
}

# Metric Alarm variables
variable "create_metric_alarm" {
  description = "Whether to create metric alarms"
  type        = bool
  default     = false
}

variable "metric_alarms" {
  description = "Map of metric alarms to create"
  type        = any
  default     = {}
}

# Log Metric Filter variables
variable "create_log_metric_filter" {
  description = "Whether to create log metric filters"
  type        = bool
  default     = false
}

variable "log_metric_filters" {
  description = "Map of log metric filters to create"
  type        = any
  default     = {}
}

# Composite Alarm variables
variable "create_composite_alarm" {
  description = "Whether to create composite alarms"
  type        = bool
  default     = false
}

variable "composite_alarms" {
  description = "Map of composite alarms to create"
  type        = any
  default     = {}
}

# CIS Alarms variables
variable "create_cis_alarms" {
  description = "Whether to create CIS benchmark alarms"
  type        = bool
  default     = false
}

variable "cis_alarms_config" {
  description = "Configuration for CIS benchmark alarms"
  type        = any
  default     = {}
}

variable "tags" {
  description = "A map of tags to assign to all resources"
  type        = map(string)
  default     = {}
}