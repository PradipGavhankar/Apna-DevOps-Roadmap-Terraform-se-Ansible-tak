# विवरण: यह स्थानीय मान बार-बार उपयोग होने वाले नाम, टैग और गणना को सरल बनाता है।
locals {
  name_prefix = "${var.project_name}-${var.environment}"
  common_tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    Owner       = var.owner
    ManagedBy   = "Terraform"
  })

  available_azs = length(var.availability_zones) > 0 ? var.availability_zones : data.aws_availability_zones.available.names
  azs           = slice(local.available_azs, 0, 2)
  nat_azs       = var.nat_gateway_mode == "single" ? [local.azs[0]] : local.azs

  subnet_tiers = {
    ingress     = var.subnet_cidrs.ingress
    application = var.subnet_cidrs.application
    database    = var.subnet_cidrs.database
    management  = var.subnet_cidrs.management
  }
}
