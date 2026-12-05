# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "landing_zone" {
  source = "../.."

  project_name                      = "monolith"
  environment                       = "prod"
  location                          = "eastus"
  owner                             = "cloud-platform"
  linux_vm_size                     = "Standard_D2s_v5"
  app_gateway_min_capacity          = 2
  app_gateway_max_capacity          = 10
  admin_ssh_public_key              = var.admin_ssh_public_key
  app_gateway_certificate_secret_id = var.app_gateway_certificate_secret_id
}
