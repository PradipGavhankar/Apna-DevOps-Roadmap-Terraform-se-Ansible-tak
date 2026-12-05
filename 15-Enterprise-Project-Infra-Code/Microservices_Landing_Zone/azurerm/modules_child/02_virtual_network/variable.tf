# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "name" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "location" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "resource_group_name" {
  type = string
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "address_space" {
  type = list(string)
}
# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "common_tags" {
  type = map(string)
}
