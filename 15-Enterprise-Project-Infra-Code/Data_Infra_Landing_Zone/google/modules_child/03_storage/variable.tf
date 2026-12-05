variable "bucket_name" {
  type        = string
  description = "वैश्विक रूप से अलग Cloud Storage bucket नाम।"
  validation {
    condition     = length(var.bucket_name) >= 3 && length(var.bucket_name) <= 63 && can(regex("^[a-z0-9][a-z0-9._-]*[a-z0-9]$", var.bucket_name))
    error_message = "Bucket नाम में 3 से 63 छोटे अक्षर, अंक, बिंदु, अंडरस्कोर या हाइफ़न हों।"
  }
}
variable "project_id" { type = string }
variable "region" { type = string }
variable "crypto_key_id" { type = string }
variable "labels" { type = map(string) }
