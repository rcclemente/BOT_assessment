module "s3_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.7.0"

  bucket        = local.bucket_name
  force_destroy = var.force_destroy

  # Bucket policy
  attach_policy                         = var.attach_policy || var.bucket_purpose != "generic"
  policy                               = var.bucket_purpose == "cloudtrail" ? data.aws_iam_policy_document.cloudtrail_bucket_policy[0].json : var.bucket_purpose == "flow-logs" ? data.aws_iam_policy_document.flow_logs_bucket_policy[0].json : var.policy_json
  attach_deny_insecure_transport_policy = var.attach_deny_insecure_transport_policy
  attach_require_latest_tls_policy     = var.attach_require_latest_tls_policy

  # Public access block
  block_public_acls       = var.block_public_acls
  block_public_policy     = var.block_public_policy
  ignore_public_acls      = var.ignore_public_acls
  restrict_public_buckets = var.restrict_public_buckets

  # Versioning
  versioning = {
    enabled    = var.versioning_enabled
    mfa_delete = var.mfa_delete
  }

  # Server-side encryption
  server_side_encryption_configuration = var.server_side_encryption_configuration != {} ? var.server_side_encryption_configuration : {
    rule = {
      apply_server_side_encryption_by_default = {
        kms_master_key_id = var.kms_master_key_id
        sse_algorithm     = var.kms_master_key_id != null ? "aws:kms" : "AES256"
      }
      bucket_key_enabled = var.kms_master_key_id != null ? var.bucket_key_enabled : null
    }
  }

  # Lifecycle rules
  lifecycle_rule = local.lifecycle_rules

  # Logging
  logging = var.logging

  # Request payer
  request_payer = var.request_payer

  # CORS
  cors_rule = var.cors_rule

  # Website configuration
  website = var.website

  # Acceleration
  acceleration_status = var.acceleration_status

  # Object lock
  object_lock_enabled = var.object_lock_enabled
  object_lock_configuration = var.object_lock_configuration

  # Replication
  replication_configuration = var.replication_configuration

  # Request metrics
  metric_configuration = var.metric_configuration

  # Inventory configuration
  inventory_configuration = var.inventory_configuration

  # Analytics configuration
  analytics_configuration = var.analytics_configuration

  # Intelligent tiering
  intelligent_tiering = var.intelligent_tiering

  tags = local.common_tags
}