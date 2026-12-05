# विवरण: यह इनपुट मान मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक सुरक्षा और आकार की जानकारी भेजता है।
variable "project_name" {
  type        = string
  description = "Project name"
  default     = "monolith"
}

# विवरण: यह इनपुट मान मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक सुरक्षा और आकार की जानकारी भेजता है।
variable "environment" {
  type        = string
  description = "Environment (dev/qa/prod)"
  default     = "dev"

  validation {
    condition     = contains(["dev", "qa", "prod"], var.environment)
    error_message = "Environment must be dev, qa or prod."
  }
}

# विवरण: यह इनपुट मान मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक सुरक्षा और आकार की जानकारी भेजता है।
variable "location" {
  type        = string
  description = "Azure region"
  default     = "West Europe"
}

# विवरण: यह इनपुट मान मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक सुरक्षा और आकार की जानकारी भेजता है।
variable "owner" {
  type    = string
  default = "platform-team"
}

# विवरण: यह इनपुट मान मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक सुरक्षा और आकार की जानकारी भेजता है।
variable "vnet_address_space" {
  type    = list(string)
  default = ["10.10.0.0/16"]
}

# विवरण: यह इनपुट मान मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक सुरक्षा और आकार की जानकारी भेजता है।
variable "subnets" {
  type = map(object({
    address_prefix = string
  }))
  default = {
    frontend    = { address_prefix = "10.10.1.0/24" }
    application = { address_prefix = "10.10.2.0/24" }
    # विवरण: यह मौजूदा क्लाउड जानकारी पढ़कर आगे के संसाधनों को उपलब्ध करता है।
    data        = { address_prefix = "10.10.3.0/24" }
    management  = { address_prefix = "10.10.4.0/24" }
    app_gateway = { address_prefix = "10.10.5.0/24" }
  }
}

# विवरण: यह इनपुट मान मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक सुरक्षा और आकार की जानकारी भेजता है।
variable "admin_username" {
  type        = string
  description = "Linux VM administrator account name."
  default     = "azureadmin"
}

# विवरण: यह इनपुट मान मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक सुरक्षा और आकार की जानकारी भेजता है।
variable "linux_vm_size" {
  type        = string
  description = "Azure VM size for the private application backend."
  default     = "Standard_B2s"
}

# विवरण: यह इनपुट मान मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक सुरक्षा और आकार की जानकारी भेजता है।
variable "app_gateway_min_capacity" {
  type        = number
  description = "Minimum autoscale instance count for Application Gateway WAF_v2."
  default     = 1

  validation {
    condition     = var.app_gateway_min_capacity >= 1 && var.app_gateway_min_capacity <= 125
    error_message = "app_gateway_min_capacity must be between 1 and 125."
  }
}

# विवरण: यह इनपुट मान मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक सुरक्षा और आकार की जानकारी भेजता है।
variable "app_gateway_max_capacity" {
  type        = number
  description = "Maximum autoscale instance count for Application Gateway WAF_v2."
  default     = 2

  validation {
    condition     = var.app_gateway_max_capacity >= var.app_gateway_min_capacity && var.app_gateway_max_capacity <= 125
    error_message = "app_gateway_max_capacity must be at least the minimum and no more than 125."
  }
}

# विवरण: यह इनपुट मान मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक सुरक्षा और आकार की जानकारी भेजता है।
variable "admin_ssh_public_key" {
  type        = string
  description = "Public SSH key for the Linux VM administrator. Password authentication is disabled."

  validation {
    condition     = can(regex("^(ssh-rsa|ssh-ed25519|ecdsa-sha2-nistp256) ", var.admin_ssh_public_key))
    error_message = "Provide a valid OpenSSH RSA, Ed25519, or ECDSA public key."
  }
}

# विवरण: यह इनपुट मान मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक सुरक्षा और आकार की जानकारी भेजता है।
variable "app_gateway_certificate_secret_id" {
  type        = string
  description = "Versionless Key Vault secret URI for the PFX certificate used by Application Gateway. The certificate secret must exist before applying the full configuration."

  validation {
    condition     = can(regex("^https://[^/]+\\.vault\\.azure\\.net/secrets/[^/]+/?$", var.app_gateway_certificate_secret_id))
    error_message = "Provide a versionless HTTPS Key Vault secret URI, such as https://<vault>.vault.azure.net/secrets/<certificate-name>/."
  }
}
