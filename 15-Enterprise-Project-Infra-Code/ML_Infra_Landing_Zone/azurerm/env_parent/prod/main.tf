# यह वातावरण Azure के मुख्य मॉड्यूल को मान देता है।
module "platform" {
  source              = "../.."
  project_name        = var.project_name
  environment         = "prod"
  owner               = var.owner
  location            = var.location
  tenant_id           = var.tenant_id
  subscription_id     = var.subscription_id
  vnet_cidr           = var.vnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  retention_days      = var.retention_days
  replication_type    = var.replication_type
}
