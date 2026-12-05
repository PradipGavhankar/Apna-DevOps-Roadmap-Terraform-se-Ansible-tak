# विवरण: यह इनपुट मान मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक सुरक्षा और आकार की जानकारी भेजता है।
variable "admin_ssh_public_key" {
  type        = string
  description = "Full OpenSSH public key line for the private Linux VM."
}

# विवरण: यह इनपुट मान मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक सुरक्षा और आकार की जानकारी भेजता है।
variable "app_gateway_certificate_secret_id" {
  type        = string
  description = "Versionless Key Vault secret URI for an already-imported PFX certificate."
}
