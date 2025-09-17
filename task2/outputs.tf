# Environment Information
output "environment" {
  description = "Environment name derived from workspace"
  value       = local.environment
}

output "workspace" {
  description = "Current Terraform workspace"
  value       = terraform.workspace
}

# VPC Outputs
output "vpc" {
  description = "VPC information"
  value = {
    id                      = module.vpc.vpc_id
    arn                     = module.vpc.vpc_arn
    cidr_block              = module.vpc.vpc_cidr_block
    public_subnets          = module.vpc.public_subnets
    private_subnets         = module.vpc.private_subnets
    database_subnets        = module.vpc.database_subnets
    internet_gateway_id     = module.vpc.internet_gateway_id
    nat_gateway_ids         = module.vpc.nat_gateway_ids
    database_subnet_group   = module.vpc.database_subnet_group
    database_subnet_group_name = module.vpc.database_subnet_group_name
    availability_zones      = module.vpc.availability_zones
  }
}

# EC2 Outputs
output "ec2" {
  description = "EC2 instance information"
  value = {
    instance_ids       = module.ec2.instance_ids
    private_ips        = module.ec2.instance_private_ips
    private_dns        = module.ec2.instance_private_dns
    public_dns         = module.ec2.instance_public_dns
    security_group_id  = module.ec2.security_group_id
    iam_role_arn       = module.ec2.iam_role_arn
  }
}

# Security-Specific Outputs
output "ec2_security" {
  description = "EC2 security-specific information"
  value = {
    least_privilege_role_arn = module.ec2_least_privilege_role.arn
    least_privilege_profile  = module.ec2_least_privilege_role.instance_profile_name
  }
}

output "kms" {
  description = "KMS key information"
  value = {
    key_id  = module.kms.key_id
    key_arn = module.kms.key_arn
    aliases = module.kms.aliases
  }
}

output "cloudtrail" {
  description = "CloudTrail information"
  value = local.security.enable_cloudtrail ? {
    trail_arn            = aws_cloudtrail.main[0].arn
    trail_name           = aws_cloudtrail.main[0].name
    s3_bucket_id         = module.cloudtrail_s3_bucket[0].s3_bucket_id
    cloudwatch_log_group = aws_cloudwatch_log_group.cloudtrail[0].name
  } : null
}

output "security_s3_buckets" {
  description = "Security-related S3 buckets"
  value = {
    cloudtrail = local.security.enable_cloudtrail ? module.cloudtrail_s3_bucket[0].s3_bucket_id : null
    flow_logs  = null
    app_data   = null
  }
}


output "secrets_manager" {
  description = "Secrets Manager information"
  value = local.security.enable_secrets_manager ? {
    secret_arn  = module.app_credentials[0].secret_arn
    secret_name = module.app_credentials[0].secret_name
  } : null
}

output "cloudwatch_alarms" {
  description = "CloudWatch alarms information"
  value = local.security.enable_cloudwatch_alarms ? {
    sns_topic_arn = module.security_alerts[0].topic_arn
    log_group_arn = local.security.enable_cloudtrail ? aws_cloudwatch_log_group.cloudtrail[0].arn : null
    alarms = local.security.enable_cloudtrail ? {
      unauthorized_api_calls = aws_cloudwatch_metric_alarm.unauthorized_api_calls[0].arn
      root_account_usage     = aws_cloudwatch_metric_alarm.root_account_usage[0].arn
    } : null
  } : null
}

output "security_features_enabled" {
  description = "Summary of enabled security features"
  value = {
    cloudtrail             = local.security.enable_cloudtrail
    vpc_flow_logs          = local.vpc.enable_flow_logs
    kms_encryption         = true
    ebs_default_encryption = local.security.enable_ebs_encryption
    s3_encryption          = local.security.enable_s3_encryption
    s3_versioning          = local.security.s3_versioning
    secrets_manager        = local.security.enable_secrets_manager
    cloudwatch_alarms      = local.security.enable_cloudwatch_alarms
    aws_config             = local.security.enable_config
    guardduty              = local.security.enable_guardduty
    security_hub           = local.security.enable_security_hub
  }
}