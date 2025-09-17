locals {
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "secrets-manager"
    }
  )

  secret_name = var.secret_name != "" ? var.secret_name : "${var.project_name}-${var.environment}-${var.secret_suffix}"
}