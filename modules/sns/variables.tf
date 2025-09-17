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

variable "topic_name" {
  description = "Name of the SNS topic. If empty, will be generated from project_name-environment-topic_suffix"
  type        = string
  default     = ""
}

variable "topic_suffix" {
  description = "Suffix for the SNS topic name when topic_name is not provided"
  type        = string
  default     = "alerts"
}

variable "display_name" {
  description = "Display name for the SNS topic"
  type        = string
  default     = null
}

variable "kms_master_key_id" {
  description = "The ID of an AWS-managed customer master key (CMK) for Amazon SNS or a custom CMK"
  type        = string
  default     = null
}

variable "topic_policy_statements" {
  description = "A map of IAM policy statements for the SNS topic"
  type        = any
  default     = {}
}

variable "create_topic_policy" {
  description = "Determines whether an SNS topic policy is created"
  type        = bool
  default     = true
}

variable "enable_default_topic_policy" {
  description = "Specifies whether to enable the default topic policy. Defaults to `true`"
  type        = bool
  default     = true
}

variable "topic_policy" {
  description = "The fully-formed AWS policy as JSON"
  type        = string
  default     = null
}

variable "delivery_policy" {
  description = "The SNS delivery policy"
  type        = string
  default     = null
}

variable "application_feedback" {
  description = "Map of application feedback options"
  type        = any
  default     = {}
}

variable "http_feedback" {
  description = "Map of HTTP feedback options"
  type        = any
  default     = {}
}

variable "lambda_feedback" {
  description = "Map of Lambda feedback options"
  type        = any
  default     = {}
}

variable "sqs_feedback" {
  description = "Map of SQS feedback options"
  type        = any
  default     = {}
}

variable "firehose_feedback" {
  description = "Map of Firehose feedback options"
  type        = any
  default     = {}
}

variable "fifo_topic" {
  description = "Boolean indicating whether or not to create a FIFO (first-in-first-out) topic"
  type        = bool
  default     = false
}

variable "content_based_deduplication" {
  description = "Boolean indicating whether or not to enable content-based deduplication for FIFO topics"
  type        = bool
  default     = null
}

variable "signature_version" {
  description = "If SignatureVersion should be 1 (SHA1) or 2 (SHA256). The signature version corresponds to the hashing algorithm used while creating the signature of the notifications, subscription confirmations, or unsubscribe confirmation messages sent by Amazon SNS"
  type        = number
  default     = null
}

variable "tracing_config" {
  description = "Tracing mode of an Amazon SNS topic. Valid values: PassThrough, Active"
  type        = string
  default     = null
}

variable "email_addresses" {
  description = "List of email addresses to subscribe to the SNS topic"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "A map of tags to assign to all resources"
  type        = map(string)
  default     = {}
}