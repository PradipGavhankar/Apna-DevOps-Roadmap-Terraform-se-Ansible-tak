variable "aws_region" { type = string }
variable "project_name" {
  type        = string
  description = "छोटा नाम जो संसाधनों के नाम में जुड़ता है।"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.project_name))
    error_message = "नाम छोटे अक्षर से शुरू हो और केवल छोटे अक्षर, अंक तथा हाइफ़न रखे।"
  }
}
variable "environment" { type = string }
variable "vpc_cidr" { type = string }
variable "availability_zones" { type = map(string) }
variable "private_subnet_cidrs" { type = map(string) }
variable "bucket_name" { type = string }
variable "catalog_name" { type = string }
