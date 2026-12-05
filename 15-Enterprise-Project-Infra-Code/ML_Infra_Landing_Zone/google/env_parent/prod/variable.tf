variable "project_name" {
  type    = string
  default = "mlplatform"
}
variable "owner" {
  type    = string
  default = "ml-platform-team"
}
variable "project_id" {
  type    = string
  default = "your-project-id"
}
variable "region" {
  type    = string
  default = "us-central1"
}
variable "zone" {
  type    = string
  default = "us-central1-a"
}
variable "subnet_cidr" {
  type    = string
  default = "10.81.0.0/20"
}
variable "machine_type" {
  type    = string
  default = "e2-standard-4"
}
variable "retention_days" {
  type    = number
  default = 30
}
variable "storage_class" {
  type    = string
  default = "STANDARD"
}
