locals {
  common_tags = merge(
    var.tags,
    {
      Environment   = var.environment
      ManagedBy     = "terraform"
      Module        = "vpc"
    }
  )

  vpc_name = "${var.project_name}-${var.environment}-vpc"

  availability_zones = length(var.availability_zones) > 0 ? var.availability_zones : data.aws_availability_zones.available.names

  public_subnet_cidrs = [
    for i, az in slice(local.availability_zones, 0, min(var.max_azs, length(local.availability_zones))) :
    cidrsubnet(var.vpc_cidr, 8, i + 1)
  ]

  private_subnet_cidrs = [
    for i, az in slice(local.availability_zones, 0, min(var.max_azs, length(local.availability_zones))) :
    cidrsubnet(var.vpc_cidr, 8, i + 101)
  ]

  database_subnet_cidrs = [
    for i, az in slice(local.availability_zones, 0, min(var.max_azs, length(local.availability_zones))) :
    cidrsubnet(var.vpc_cidr, 8, i + 201)
  ]
}