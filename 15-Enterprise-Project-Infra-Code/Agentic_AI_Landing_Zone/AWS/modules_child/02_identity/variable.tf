variable "name" {
  type        = string
  description = "इस संसाधन के लिए name का मान।"
}
variable "trusted_runtime_role_arn" {
  type        = string
  description = "उस runtime भूमिका का ARN जिसे यह भूमिका ग्रहण करने की अनुमति है।"
  validation {
    condition     = can(regex("^arn:aws:iam::[0-9]{12}:role/.+", var.trusted_runtime_role_arn))
    error_message = "एक वैध IAM role ARN दें।"
  }
}
variable "model_arn" {
  type        = string
  description = "केवल स्वीकृत Bedrock foundation model का पूरा ARN।"
  validation {
    condition     = can(regex("^arn:aws:bedrock:[a-z0-9-]+::foundation-model/.+", var.model_arn))
    error_message = "एक निश्चित Bedrock foundation model ARN दें।"
  }
}
variable "tags" {
  type        = map(string)
  description = "इस संसाधन के लिए tags का मान।"
}
