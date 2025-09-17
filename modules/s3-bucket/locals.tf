locals {
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "s3-bucket"
    }
  )

  bucket_name = var.bucket_name != "" ? var.bucket_name : "${var.project_name}-${var.environment}-${var.bucket_suffix}"

  # Default lifecycle rules based on bucket purpose
  default_lifecycle_rules = var.bucket_purpose == "logs" ? tolist([
    {
      id     = "transition-and-expiration"
      status = "Enabled"
      filter = { prefix = "" }
      transition = [{
        days          = var.glacier_transition_days
        storage_class = "GLACIER"
      }]
      noncurrent_version_transition = []
      expiration = {
        days = var.expiration_days
      }
      noncurrent_version_expiration = {
        noncurrent_days = 30
      }
    }
  ]) : var.bucket_purpose == "data" ? tolist([
    {
      id     = "intelligent-tiering"
      status = "Enabled"
      filter = { prefix = "" }
      transition = [
        {
          days          = 30
          storage_class = "STANDARD_IA"
        },
        {
          days          = var.glacier_transition_days
          storage_class = "GLACIER"
        }
      ]
      noncurrent_version_transition = [{
        noncurrent_days = 30
        storage_class   = "STANDARD_IA"
      }]
      expiration = {
        days = 365
      }
      noncurrent_version_expiration = {
        noncurrent_days = 90
      }
    }
  ]) : tolist([])

  lifecycle_rules = length(var.lifecycle_rules) > 0 ? var.lifecycle_rules : local.default_lifecycle_rules
}