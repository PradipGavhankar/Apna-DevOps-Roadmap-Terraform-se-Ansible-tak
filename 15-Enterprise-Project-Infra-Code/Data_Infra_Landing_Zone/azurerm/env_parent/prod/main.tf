# यह prod Azure प्रवेश-बिंदु से मूल आधार चलाता है।
module "data_landing_zone" {
  source                      = "../.."
  project_name                = var.project_name
  environment                 = "prod"
  location                    = var.location
  subscription_id             = var.subscription_id
  storage_account_name        = var.storage_account_name
  key_vault_name              = var.key_vault_name
  purview_name                = var.purview_name
  managed_resource_group_name = var.managed_resource_group_name
  replication_type            = var.replication_type
  vnet_cidr                   = var.vnet_cidr
  subnet_cidr                 = var.subnet_cidr
}
