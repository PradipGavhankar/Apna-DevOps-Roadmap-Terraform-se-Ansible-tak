# यह वातावरण अपनी चुनी हुई जगह के मान साझा मूल ढाँचे को देता है।
locals { tags = { project = "agentic-ai", environment = basename(path.module), owner = var.owner, managed_by = "Terraform" } }
module "landing_zone" {
  source                       = "../.."
  name                         = var.name
  location                     = var.location
  tenant_id                    = var.tenant_id
  vnet_cidr                    = var.vnet_cidr
  runtime_subnet_cidr          = var.runtime_subnet_cidr
  private_endpoint_subnet_cidr = var.private_endpoint_subnet_cidr
  log_retention_days           = var.log_retention_days
  tags                         = local.tags
}
