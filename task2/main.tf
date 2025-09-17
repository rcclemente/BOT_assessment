# KMS Module for Encryption
module "kms" {
  source  = "terraform-aws-modules/kms/aws"
  version = "4.1.0"

  description             = "Master KMS key for ${local.environment} environment"
  deletion_window_in_days = local.security.kms_deletion_window
  enable_key_rotation     = true

  aliases = ["${local.name_prefix}-master"]

  key_administrators = ["arn:aws:iam::${local.current_account.account_id}:root"]
  key_users          = ["arn:aws:iam::${local.current_account.account_id}:root"]
  key_service_users  = [
    "arn:aws:iam::${local.current_account.account_id}:root"
  ]

  key_service_roles_for_autoscaling = []

  # Additional policy for CloudWatch Logs and CloudTrail services
  key_statements = [
    {
      sid    = "CloudWatchLogsAccess"
      effect = "Allow"
      principals = [
        {
          type        = "Service"
          identifiers = ["logs.${var.aws_region}.amazonaws.com"]
        }
      ]
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ]
      resources = ["*"]
      condition = [
        {
          test     = "ArnEquals"
          variable = "kms:EncryptionContext:aws:logs:arn"
          values   = ["arn:aws:logs:${var.aws_region}:${local.current_account.account_id}:log-group:/aws/cloudtrail/${local.name_prefix}"]
        }
      ]
    },
    {
      sid    = "CloudTrailAccess"
      effect = "Allow"
      principals = [
        {
          type        = "Service"
          identifiers = ["cloudtrail.amazonaws.com"]
        }
      ]
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ]
      resources = ["*"]
      condition = [
        {
          test     = "StringEquals"
          variable = "aws:SourceAccount"
          values   = ["${local.current_account.account_id}"]
        }
      ]
    },
    {
      sid    = "VPCFlowLogsAccess"
      effect = "Allow"
      principals = [
        {
          type        = "Service"
          identifiers = ["delivery.logs.amazonaws.com"]
        }
      ]
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ]
      resources = ["*"]
      condition = [
        {
          test     = "StringEquals"
          variable = "aws:SourceAccount"
          values   = ["${local.current_account.account_id}"]
        }
      ]
    }
  ]

  tags = local.common_tags
}

# VPC Module with Enhanced Security
module "vpc" {
  source = "../modules/vpc"

  project_name       = var.project_name
  environment        = local.environment
  region             = var.aws_region
  vpc_cidr           = var.vpc_cidr
  availability_zones = local.availability_zones
  max_azs            = local.vpc.max_azs

  enable_nat_gateway     = local.vpc.enable_nat_gateway
  single_nat_gateway     = local.vpc.single_nat_gateway
  one_nat_gateway_per_az = local.vpc.one_nat_gateway_per_az

  create_database_subnets = local.vpc.create_database_subnets
  enable_flow_logs        = local.vpc.enable_flow_logs

  tags = local.common_tags
}

# S3 Bucket for CloudTrail Logs
module "cloudtrail_s3_bucket" {
  source = "../modules/s3-bucket"
  count  = local.security.enable_cloudtrail ? 1 : 0

  project_name   = var.project_name
  environment    = local.environment
  region         = var.aws_region
  bucket_suffix  = "cloudtrail"
  bucket_purpose = "cloudtrail"

  force_destroy = local.environment != "production"

  kms_master_key_id = module.kms.key_id
  versioning_enabled = local.security.s3_versioning

  glacier_transition_days = local.security.s3_glacier_transition_days
  expiration_days         = local.security.cloudtrail_s3_retention

  cloudtrail_source_arns = [
    "arn:aws:cloudtrail:${var.aws_region}:${local.current_account.account_id}:trail/${local.name_prefix}-trail"
  ]

  tags = local.common_tags
}

# CloudWatch Log Group for CloudTrail
resource "aws_cloudwatch_log_group" "cloudtrail" {
  count = local.security.enable_cloudtrail ? 1 : 0

  name              = "/aws/cloudtrail/${local.name_prefix}"
  retention_in_days = local.security.cloudwatch_log_retention
  kms_key_id        = module.kms.key_arn

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-cloudtrail-log-group"
    }
  )
}

# CloudTrail
resource "aws_cloudtrail" "main" {
  count = local.security.enable_cloudtrail ? 1 : 0

  name                          = "${local.name_prefix}-trail"
  s3_bucket_name                = module.cloudtrail_s3_bucket[0].s3_bucket_id
  cloud_watch_logs_group_arn    = "${aws_cloudwatch_log_group.cloudtrail[0].arn}:*"
  cloud_watch_logs_role_arn     = module.cloudtrail_role[0].arn
  enable_logging                = true
  enable_log_file_validation    = true
  include_global_service_events = true
  is_multi_region_trail         = true
  is_organization_trail         = false
  kms_key_id                    = module.kms.key_arn

  event_selector {
    read_write_type           = "All"
    include_management_events = true
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-trail"
    }
  )

  depends_on = [
    module.cloudtrail_s3_bucket,
    module.cloudtrail_role,
    aws_iam_role_policy_attachment.cloudtrail
  ]
}

# IAM Role for CloudTrail CloudWatch Logs
module "cloudtrail_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "6.2.1"
  count   = local.security.enable_cloudtrail ? 1 : 0

  create = true
  name   = "${local.name_prefix}-ct-cw"

  trust_policy_permissions = {
    TrustCloudTrailService = {
      actions = ["sts:AssumeRole"]
      principals = [{
        type        = "Service"
        identifiers = ["cloudtrail.amazonaws.com"]
      }]
    }
  }

  description = "Role for CloudTrail to write to CloudWatch Logs"

  tags = local.common_tags
}

# IAM Policy for CloudTrail CloudWatch Logs
module "cloudtrail_policy" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-policy"
  version = "6.2.1"
  count   = local.security.enable_cloudtrail ? 1 : 0

  name        = "${local.name_prefix}-ct-cw"
  description = "Policy for CloudTrail to write to CloudWatch Logs"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "${aws_cloudwatch_log_group.cloudtrail[0].arn}:*"
      }
    ]
  })

  tags = local.common_tags
}

# Attach policy to CloudTrail role
resource "aws_iam_role_policy_attachment" "cloudtrail" {
  count = local.security.enable_cloudtrail ? 1 : 0

  role       = module.cloudtrail_role[0].name
  policy_arn = module.cloudtrail_policy[0].arn
}

# EC2 Module with Security Hardening 
module "ec2" {
  source = "../modules/ec2"

  project_name = var.project_name
  environment  = local.environment
  region       = var.aws_region

  instance_name_suffix = "secure"
  instance_count       = local.ec2.instance_count
  instance_type        = local.ec2.instance_type
  key_name             = ""

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  create_security_group = true
  ingress_rules         = local.ec2_ingress_rules

  associate_public_ip_address = false
  monitoring                  = true

  create_iam_instance_profile = true
  iam_policy_arns = [
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
    "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
  ]

  root_volume_type      = "gp3"
  root_volume_size      = 20
  root_volume_encrypted = true
  kms_key_id            = module.kms.key_arn

  tags = local.common_tags

  depends_on = [module.vpc]
}

# IAM Role with Least Privilege for EC2
module "ec2_least_privilege_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "6.2.1"

  create = true
  name   = "${local.name_prefix}-ec2-lp"

  trust_policy_permissions = {
    TrustEC2Service = {
      actions = ["sts:AssumeRole"]
      principals = [{
        type        = "Service"
        identifiers = ["ec2.amazonaws.com"]
      }]
    }
  }

  create_instance_profile = true

  description = "Least privilege role for EC2 instances"

  tags = local.common_tags
}

# IAM Policy with Least Privilege for EC2
module "ec2_least_privilege_policy" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-policy"
  version = "6.2.1"

  name        = "${local.name_prefix}-ec2-lp"
  description = "Least privilege policy for EC2 instances"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CloudWatchLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "arn:aws:logs:${var.aws_region}:${local.current_account.account_id}:*"
      },
      {
        Sid    = "SecretsManagerRead"
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = "arn:aws:secretsmanager:${var.aws_region}:${local.current_account.account_id}:secret:${local.name_prefix}-*"
      }
    ]
  })

  tags = local.common_tags
}

# Attach least privilege policy to EC2 role
resource "aws_iam_role_policy_attachment" "ec2_least_privilege" {
  role       = module.ec2_least_privilege_role.name
  policy_arn = module.ec2_least_privilege_policy.arn
}

resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = module.ec2_least_privilege_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# AWS Secrets Manager for Sensitive Data
module "app_credentials" {
  source = "../modules/secrets-manager"
  count  = local.security.enable_secrets_manager ? 1 : 0

  project_name = var.project_name
  environment  = local.environment
  region       = var.aws_region

  secret_suffix   = "app-credentials"
  description     = "Application credentials for ${local.environment}"
  kms_key_id      = module.kms.key_id

  recovery_window_in_days = local.environment == "production" ? 30 : 7

  create_random_password = true
  random_password_length = 32

  # Don't set secret_string when using create_random_password
  # The module will generate the random password automatically

  create_policy = false

  tags = local.common_tags
}

# SNS Topic for Security Alerts
module "security_alerts" {
  source = "../modules/sns"
  count  = local.security.enable_cloudwatch_alarms ? 1 : 0

  project_name = var.project_name
  environment  = local.environment
  region       = var.aws_region

  topic_suffix      = "security-alerts"
  display_name      = "Security Alerts for ${local.environment}"
  kms_master_key_id = module.kms.key_id

  email_addresses = var.alarm_notification_email != "" ? [var.alarm_notification_email] : []

  tags = local.common_tags
}

# CloudWatch Log Metric Filters
resource "aws_cloudwatch_log_metric_filter" "unauthorized_api_calls" {
  count = local.security.enable_cloudwatch_alarms && local.security.enable_cloudtrail ? 1 : 0

  name           = "UnauthorizedAPICalls"
  log_group_name = aws_cloudwatch_log_group.cloudtrail[0].name
  pattern        = "{ ($.errorCode = *UnauthorizedOperation) || ($.errorCode = AccessDenied*) }"

  metric_transformation {
    name      = "UnauthorizedAPICalls"
    namespace = "CloudTrailMetrics"
    value     = "1"
  }

  depends_on = [aws_cloudwatch_log_group.cloudtrail]
}

resource "aws_cloudwatch_log_metric_filter" "root_account_usage" {
  count = local.security.enable_cloudwatch_alarms && local.security.enable_cloudtrail ? 1 : 0

  name           = "RootAccountUsage"
  log_group_name = aws_cloudwatch_log_group.cloudtrail[0].name
  pattern        = "{ $.userIdentity.type = \"Root\" && $.userIdentity.invokedBy NOT EXISTS && $.eventType != \"AwsServiceEvent\" }"

  metric_transformation {
    name      = "RootAccountUsage"
    namespace = "CloudTrailMetrics"
    value     = "1"
  }

  depends_on = [aws_cloudwatch_log_group.cloudtrail]
}

# CloudWatch Metric Alarms
resource "aws_cloudwatch_metric_alarm" "unauthorized_api_calls" {
  count = local.security.enable_cloudwatch_alarms && local.security.enable_cloudtrail ? 1 : 0

  alarm_name          = "${local.name_prefix}-unauthorized-api-calls"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "UnauthorizedAPICalls"
  namespace           = "CloudTrailMetrics"
  period              = "300"
  statistic           = "Sum"
  threshold           = "10"
  alarm_description   = "This metric monitors unauthorized API calls"
  alarm_actions       = [module.security_alerts[0].topic_arn]

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-unauthorized-api-calls"
    }
  )

  depends_on = [aws_cloudwatch_log_metric_filter.unauthorized_api_calls]
}

resource "aws_cloudwatch_metric_alarm" "root_account_usage" {
  count = local.security.enable_cloudwatch_alarms && local.security.enable_cloudtrail ? 1 : 0

  alarm_name          = "${local.name_prefix}-root-account-usage"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "RootAccountUsage"
  namespace           = "CloudTrailMetrics"
  period              = "300"
  statistic           = "Sum"
  threshold           = "0"
  alarm_description   = "This metric monitors root account usage"
  alarm_actions       = [module.security_alerts[0].topic_arn]

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-root-account-usage"
    }
  )

  depends_on = [aws_cloudwatch_log_metric_filter.root_account_usage]
}

# Enable EBS Default Encryption
resource "aws_ebs_encryption_by_default" "main" {
  count = local.security.enable_ebs_encryption ? 1 : 0

  enabled = true
}

resource "aws_ebs_default_kms_key" "main" {
  count = local.security.enable_ebs_encryption ? 1 : 0

  key_arn = module.kms.key_arn
}
