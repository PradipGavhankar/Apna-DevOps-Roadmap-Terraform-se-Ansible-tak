# यह वातावरण अपनी चुनी हुई जगह के मान साझा मूल ढाँचे को देता है।
locals { tags = { Project = "agentic-ai", Environment = basename(path.module), Owner = var.owner, ManagedBy = "Terraform" } }
module "landing_zone" {
  source                   = "../.."
  name                     = var.name
  region                   = var.region
  vpc_cidr                 = var.vpc_cidr
  subnet_cidrs             = var.subnet_cidrs
  availability_zones       = var.availability_zones
  trusted_runtime_role_arn = var.trusted_runtime_role_arn
  model_arn                = var.model_arn
  log_retention_days       = var.log_retention_days
  keep_images              = var.keep_images
  tags                     = local.tags
}
