variable "bucket_name" {
  type        = string
  description = "वैश्विक रूप से अलग S3 bucket नाम।"
  validation {
    condition     = length(var.bucket_name) >= 3 && length(var.bucket_name) <= 63 && can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.bucket_name))
    error_message = "S3 bucket नाम में 3 से 63 छोटे अक्षर, अंक, बिंदु या हाइफ़न हों।"
  }
}
variable "kms_key_arn" { type = string }
variable "common_tags" { type = map(string) }
