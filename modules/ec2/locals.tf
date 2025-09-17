locals {
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "ec2"
    }
  )

  instance_name = "${var.project_name}-${var.environment}-${var.instance_name_suffix}"

  user_data = var.user_data != "" ? base64encode(var.user_data) : null

  security_group_name = "${var.project_name}-${var.environment}-ec2-sg"
}