# यह निजी कार्यस्थल बनाता है, कोई प्रशिक्षण या अनुमान काम नहीं चलाता।
resource "aws_sagemaker_domain" "this" {
  domain_name             = var.domain_name
  auth_mode               = "IAM"
  app_network_access_type = "VpcOnly"
  vpc_id                  = var.vpc_id
  subnet_ids              = var.subnet_ids
  default_user_settings {
    execution_role  = var.execution_role_arn
    security_groups = [var.security_group_id]
  }
  tags = var.tags
}
resource "aws_sagemaker_user_profile" "this" {
  domain_id         = aws_sagemaker_domain.this.id
  user_profile_name = var.user_name
  user_settings { execution_role = var.execution_role_arn }
  tags = var.tags
}
