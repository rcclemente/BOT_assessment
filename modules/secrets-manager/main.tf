module "secrets_manager" {
  source  = "terraform-aws-modules/secrets-manager/aws"
  version = "2.0.0"

  # Secret configuration
  name                    = local.secret_name
  description             = var.description
  kms_key_id              = var.kms_key_id
  create_policy           = var.create_policy
  policy_statements       = var.policy_statements
  replica                 = var.replica

  # Recovery configuration
  recovery_window_in_days = var.recovery_window_in_days
  ignore_secret_changes   = var.ignore_secret_changes

  # Secret value configuration
  create_random_password           = var.create_random_password
  random_password_length          = var.random_password_length
  random_password_override_special = var.random_password_override_special

  secret_string = var.secret_string
  secret_binary = var.secret_binary

  # Version configuration
  version_stages = var.version_stages

  tags = local.common_tags
}