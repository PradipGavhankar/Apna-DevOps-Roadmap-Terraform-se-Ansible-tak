# यह पर्यावरण की Terraform जड़ में प्रदाता की संगत सीमा तय करता है।
terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = { source = "hashicorp/google", version = ">= 7.0, < 8.0" }
  }
}
