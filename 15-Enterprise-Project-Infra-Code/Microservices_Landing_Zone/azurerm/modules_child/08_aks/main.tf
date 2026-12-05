# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "azurerm_kubernetes_cluster" "this" {
  name                      = var.name
  location                  = var.location
  resource_group_name       = var.resource_group_name
  dns_prefix                = var.dns_prefix
  kubernetes_version        = var.kubernetes_version
  private_cluster_enabled   = true
  sku_tier                  = "Standard"
  automatic_upgrade_channel = "stable"
  node_resource_group       = "${var.resource_group_name}-nodes"
  tags                      = var.common_tags

  identity {
    type         = "UserAssigned"
    identity_ids = [var.identity_id]
  }

  default_node_pool {
    name                 = "system"
    vm_size              = var.node_vm_size
    node_count           = var.node_count
    vnet_subnet_id       = var.node_subnet_id
    type                 = "VirtualMachineScaleSets"
    auto_scaling_enabled = true
    min_count            = var.node_count
    max_count            = var.node_count + 3
    os_disk_type         = "Ephemeral"
  }

  oms_agent {
    log_analytics_workspace_id = var.log_analytics_workspace_id
  }

  azure_policy_enabled      = true
  workload_identity_enabled = true
  oidc_issuer_enabled       = true
  image_cleaner_enabled     = true
}

# विवरण: यह मौजूदा क्लाउड जानकारी पढ़कर सुरक्षित व्यवस्था देता है।
data "azurerm_client_config" "current" {}

# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "azurerm_role_assignment" "acr_pull" {
  scope                = var.acr_id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.this.kubelet_identity[0].object_id
}
