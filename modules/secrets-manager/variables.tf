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

variable "secret_name" {
  description = "Name of the secret. If empty, will be generated from project_name-environment-secret_suffix"
  type        = string
  default     = ""
}

variable "secret_suffix" {
  description = "Suffix for the secret name when secret_name is not provided"
  type        = string
  default     = "credentials"
}

variable "description" {
  description = "Description of the secret"
  type        = string
  default     = null
}

variable "kms_key_id" {
  description = "ARN or Id of the AWS KMS key to be used to encrypt the secret values in the versions stored in this secret"
  type        = string
  default     = null
}

variable "create_policy" {
  description = "Determines whether to attach a resource-based policy to the secret"
  type        = bool
  default     = false
}

variable "policy_statements" {
  description = "A map of IAM policy statements to apply as a resource-based policy"
  type        = any
  default     = {}
}

variable "replica" {
  description = "Configuration block to support secret replication"
  type        = any
  default     = {}
}


variable "recovery_window_in_days" {
  description = "Number of days that AWS Secrets Manager waits before it can delete the secret"
  type        = number
  default     = 30
}

variable "ignore_secret_changes" {
  description = "Determines whether or not Terraform will ignore changes made externally to `secret_string` or `secret_binary`"
  type        = bool
  default     = false
}

variable "create_random_password" {
  description = "Determines whether to create random password for secret"
  type        = bool
  default     = false
}

variable "random_password_length" {
  description = "Length of the random password created"
  type        = number
  default     = 32
}

variable "random_password_override_special" {
  description = "Supply your own list of special characters to use for string generation"
  type        = string
  default     = null
}

variable "secret_string" {
  description = "Specifies text data that you want to encrypt and store in this version of the secret"
  type        = string
  default     = null
  sensitive   = true
}

variable "secret_binary" {
  description = "Specifies binary data that you want to encrypt and store in this version of the secret"
  type        = string
  default     = null
  sensitive   = true
}

variable "version_stages" {
  description = "Specifies a list of staging labels that are attached to this version of the secret"
  type        = list(string)
  default     = null
}

variable "tags" {
  description = "A map of tags to assign to all resources"
  type        = map(string)
  default     = {}
}