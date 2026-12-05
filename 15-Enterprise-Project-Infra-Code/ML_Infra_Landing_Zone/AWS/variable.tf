variable "project_name" {
  type        = string
  description = "छोटा परियोजना नाम"
  validation {
    condition     = can(regex("^[a-z0-9-]{2,18}$", var.project_name))
    error_message = "नाम में 2 से 18 छोटे अक्षर, अंक या डैश रखें।"
  }
}
variable "environment" {
  type        = string
  description = "पर्यावरण"
  validation {
    condition     = contains(["dev", "qa", "prod"], var.environment)
    error_message = "पर्यावरण dev, qa या prod होना चाहिए।"
  }
}
variable "owner" {
  type        = string
  description = "जिम्मेदार टीम"
}
variable "region" {
  type        = string
  description = "AWS क्षेत्र"
}
variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR"
}
variable "subnet_cidrs" {
  type        = list(string)
  description = "निजी subnet CIDR"
}
variable "availability_zones" {
  type        = list(string)
  description = "उपलब्धता क्षेत्र"
}
variable "interface_services" {
  type    = list(string)
  default = ["sagemaker.api", "sagemaker.runtime", "sts", "logs", "ecr.api", "ecr.dkr"]
}
variable "user_name" {
  type        = string
  description = "SageMaker उपयोगकर्ता प्रोफ़ाइल नाम"
}
variable "log_retention_days" {
  type    = number
  default = 90
}
