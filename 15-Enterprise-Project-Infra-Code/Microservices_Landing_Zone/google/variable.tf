# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "project_id" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "region" {
  type    = string
  default = "us-central1"
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "project_name" {
  type    = string
  default = "microservices"
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "environment" {
  type    = string
  default = "dev"
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "subnet_cidr" {
  type    = string
  default = "10.70.0.0/20"
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "pods_cidr" {
  type    = string
  default = "10.71.0.0/16"
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "services_cidr" {
  type    = string
  default = "10.72.0.0/20"
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "machine_type" {
  type    = string
  default = "e2-standard-4"
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "node_count" {
  type    = number
  default = 2
}
