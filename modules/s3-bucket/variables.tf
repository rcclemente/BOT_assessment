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

variable "bucket_name" {
  description = "Name of the S3 bucket. If empty, will be generated"
  type        = string
  default     = ""
}

variable "bucket_suffix" {
  description = "Suffix for the bucket name when bucket_name is not provided"
  type        = string
  default     = "data"
}

variable "bucket_purpose" {
  description = "Purpose of the bucket (generic, logs, data, cloudtrail, flow-logs)"
  type        = string
  default     = "generic"
  validation {
    condition     = contains(["generic", "logs", "data", "cloudtrail", "flow-logs"], var.bucket_purpose)
    error_message = "Bucket purpose must be one of: generic, logs, data, cloudtrail, flow-logs."
  }
}

variable "force_destroy" {
  description = "A boolean that indicates all objects should be deleted from the bucket so that the bucket can be destroyed without error"
  type        = bool
  default     = false
}

# Policy variables
variable "attach_policy" {
  description = "Controls if S3 bucket should have bucket policy attached"
  type        = bool
  default     = false
}

variable "policy_json" {
  description = "A valid bucket policy JSON document"
  type        = string
  default     = null
}

variable "attach_deny_insecure_transport_policy" {
  description = "Controls if S3 bucket should have deny non-SSL transport policy attached"
  type        = bool
  default     = true
}

variable "attach_require_latest_tls_policy" {
  description = "Controls if S3 bucket should require the latest version of TLS"
  type        = bool
  default     = true
}

# Public access block
variable "block_public_acls" {
  description = "Whether Amazon S3 should block public ACLs for this bucket"
  type        = bool
  default     = true
}

variable "block_public_policy" {
  description = "Whether Amazon S3 should block public bucket policies for this bucket"
  type        = bool
  default     = true
}

variable "ignore_public_acls" {
  description = "Whether Amazon S3 should ignore public ACLs for this bucket"
  type        = bool
  default     = true
}

variable "restrict_public_buckets" {
  description = "Whether Amazon S3 should restrict public bucket policies for this bucket"
  type        = bool
  default     = true
}

# Versioning
variable "versioning_enabled" {
  description = "Enable versioning"
  type        = bool
  default     = true
}

variable "mfa_delete" {
  description = "Enable MFA delete for either Change the versioning state of your bucket or Permanently delete an object version"
  type        = bool
  default     = false
}

# Encryption
variable "server_side_encryption_configuration" {
  description = "Map containing server-side encryption configuration"
  type        = any
  default     = {}
}

variable "kms_master_key_id" {
  description = "The AWS KMS master key ID used for the SSE-KMS encryption"
  type        = string
  default     = null
}

variable "bucket_key_enabled" {
  description = "Whether or not to use Amazon S3 Bucket Keys for SSE-KMS"
  type        = bool
  default     = true
}

# Lifecycle
variable "lifecycle_rules" {
  description = "List of maps containing configuration of object lifecycle management"
  type        = any
  default     = []
}

variable "glacier_transition_days" {
  description = "Number of days after which to transition objects to Glacier storage class"
  type        = number
  default     = 90
}

variable "expiration_days" {
  description = "Number of days after which to expiration objects"
  type        = number
  default     = 365
}

# Logging
variable "logging" {
  description = "Map containing access bucket logging configuration"
  type        = map(string)
  default     = {}
}

# Request payer
variable "request_payer" {
  description = "Specifies who should bear the cost of Amazon S3 data transfer"
  type        = string
  default     = "BucketOwner"
}

# CORS
variable "cors_rule" {
  description = "List of maps containing rules for Cross-Origin Resource Sharing"
  type        = any
  default     = []
}

# Website
variable "website" {
  description = "Map containing static web-site hosting or redirect configuration"
  type        = map(string)
  default     = {}
}

# Transfer acceleration
variable "acceleration_status" {
  description = "Sets the accelerate configuration of an existing bucket. Can be Enabled or Suspended"
  type        = string
  default     = null
}

# Object lock
variable "object_lock_enabled" {
  description = "Whether S3 bucket should have an Object Lock configuration enabled"
  type        = bool
  default     = false
}

variable "object_lock_configuration" {
  description = "Map containing S3 object locking configuration"
  type        = any
  default     = {}
}

# Replication
variable "replication_configuration" {
  description = "Map containing cross-region replication configuration"
  type        = any
  default     = {}
}

# Metrics
variable "metric_configuration" {
  description = "Map containing bucket metric configuration"
  type        = any
  default     = []
}

# Inventory
variable "inventory_configuration" {
  description = "Map containing S3 inventory configuration"
  type        = any
  default     = {}
}

# Analytics
variable "analytics_configuration" {
  description = "Map containing bucket analytics configuration"
  type        = any
  default     = {}
}

# Intelligent tiering
variable "intelligent_tiering" {
  description = "Map containing intelligent tiering configuration"
  type        = any
  default     = {}
}

# Service-specific variables
variable "cloudtrail_source_arns" {
  description = "List of CloudTrail ARNs that can write to this bucket"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "A map of tags to assign to all resources"
  type        = map(string)
  default     = {}
}