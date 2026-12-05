variable "project_name" {
  type    = string
  default = "mlplatform"
}
variable "owner" {
  type    = string
  default = "ml-platform-team"
}
variable "region" {
  type    = string
  default = "us-east-1"
}
variable "vpc_cidr" {
  type    = string
  default = "10.61.0.0/16"
}
variable "subnet_cidrs" {
  type    = list(string)
  default = ["10.61.1.0/24", "10.61.2.0/24"]
}
variable "availability_zones" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
}
variable "user_name" {
  type    = string
  default = "ml-engineer"
}
variable "log_retention_days" {
  type    = number
  default = 30
}
