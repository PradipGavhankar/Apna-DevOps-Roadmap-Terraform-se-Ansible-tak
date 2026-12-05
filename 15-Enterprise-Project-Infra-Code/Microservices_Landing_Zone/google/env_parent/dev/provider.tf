# विवरण: यह क्लाउड सेवा का क्षेत्र और पहुँच आधार तय करता है।
provider "google" {
  project = var.project_id
  region  = var.region
}
