locals {
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "sns"
    }
  )

  topic_name = var.topic_name != "" ? var.topic_name : "${var.project_name}-${var.environment}-${var.topic_suffix}"

  subscriptions = var.email_addresses != [] ? {
    for idx, email in var.email_addresses :
    "email-${idx}" => {
      protocol = "email"
      endpoint = email
    }
  } : {}
}