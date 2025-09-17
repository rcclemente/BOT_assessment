module "sns_topic" {
  source  = "terraform-aws-modules/sns/aws"
  version = "6.2.0"

  name              = local.topic_name
  display_name      = var.display_name
  kms_master_key_id = var.kms_master_key_id

  topic_policy_statements = var.topic_policy_statements

  subscriptions = local.subscriptions

  create_topic_policy = var.create_topic_policy
  enable_default_topic_policy = var.enable_default_topic_policy
  topic_policy = var.topic_policy

  delivery_policy = var.delivery_policy

  application_feedback = var.application_feedback
  http_feedback        = var.http_feedback
  lambda_feedback      = var.lambda_feedback
  sqs_feedback         = var.sqs_feedback
  firehose_feedback    = var.firehose_feedback

  fifo_topic                  = var.fifo_topic
  content_based_deduplication = var.content_based_deduplication
  signature_version           = var.signature_version
  tracing_config              = var.tracing_config

  tags = local.common_tags
}