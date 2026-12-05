# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "project_id" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "region" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "name_prefix" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "network_name" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "subnet_name" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "pods_range_name" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "services_range_name" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "node_service_account" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "kms_key_id" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "machine_type" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "node_count" {
  type = number
}
