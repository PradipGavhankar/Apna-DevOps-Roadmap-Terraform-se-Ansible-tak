# यह कुंजी अन्य डेटा संसाधनों के भंडारण को कूटबद्ध करती है।
resource "aws_kms_key" "data" {
  description             = "${var.name_prefix} data encryption key"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  tags                    = var.common_tags
}

resource "aws_kms_alias" "data" {
  name          = "alias/${var.name_prefix}-data"
  target_key_id = aws_kms_key.data.key_id
}
