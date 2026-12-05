variable "project_id" {
  type        = string
  description = "मौजूदा Google Cloud project का ID।"
  validation {
    condition     = length(var.project_id) >= 6 && length(var.project_id) <= 30
    error_message = "Project ID 6 से 30 अक्षरों का होना चाहिए।"
  }
}
variable "project_name" { type = string }
variable "environment" { type = string }
variable "region" { type = string }
variable "subnet_cidr" { type = string }
variable "bucket_name" { type = string }
variable "dataset_id" { type = string }
