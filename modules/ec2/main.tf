resource "aws_security_group" "ec2" {
  count = var.create_security_group ? 1 : 0

  name        = local.security_group_name
  description = "Security group for ${local.instance_name} EC2 instance"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      description = ingress.value.description
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
      self        = lookup(ingress.value, "self", false)
    }
  }

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    local.common_tags,
    {
      Name = local.security_group_name
    }
  )
}

resource "aws_iam_role" "ec2" {
  count = var.create_iam_instance_profile ? 1 : 0

  name = "${local.instance_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "ec2_policies" {
  count = var.create_iam_instance_profile ? length(var.iam_policy_arns) : 0

  role       = aws_iam_role.ec2[0].name
  policy_arn = var.iam_policy_arns[count.index]
}

resource "aws_iam_instance_profile" "ec2" {
  count = var.create_iam_instance_profile ? 1 : 0

  name = "${local.instance_name}-profile"
  role = aws_iam_role.ec2[0].name

  tags = local.common_tags
}

module "ec2_instance" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "6.1.1"

  count = var.instance_count

  name = "${local.instance_name}-${count.index + 1}"

  ami                     = coalesce(var.ami_id, data.aws_ami.amazon_linux.id)
  instance_type           = var.instance_type
  key_name                = var.key_name
  monitoring              = var.monitoring
  vpc_security_group_ids  = var.create_security_group ? concat([aws_security_group.ec2[0].id], var.additional_security_group_ids) : var.additional_security_group_ids
  subnet_id               = var.subnet_ids[count.index % length(var.subnet_ids)]
  iam_instance_profile    = var.create_iam_instance_profile ? aws_iam_instance_profile.ec2[0].name : var.iam_instance_profile

  associate_public_ip_address = var.associate_public_ip_address

  user_data_base64 = local.user_data

  root_block_device = {
    volume_type = var.root_volume_type
    volume_size = var.root_volume_size
    encrypted   = var.root_volume_encrypted
    kms_key_id  = var.kms_key_id
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${local.instance_name}-${count.index + 1}"
    }
  )
}