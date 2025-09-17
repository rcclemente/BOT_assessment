data "aws_vpc" "selected" {
  id = var.vpc_id
}

data "aws_subnet" "database" {
  count = length(var.subnet_ids)
  id    = var.subnet_ids[count.index]
}

