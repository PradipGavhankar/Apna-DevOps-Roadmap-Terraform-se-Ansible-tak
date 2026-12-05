# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "name" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "resource_group_name" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "virtual_network_name" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "address_prefixes" {
  type = list(string)
}
