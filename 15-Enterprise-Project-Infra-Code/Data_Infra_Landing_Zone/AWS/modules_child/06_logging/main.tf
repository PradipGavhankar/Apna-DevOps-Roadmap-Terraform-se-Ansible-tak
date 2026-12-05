# यह Glue सेवा के लिए कूटबद्ध अभिलेख समूह बनाता है।
resource "aws_cloudwatch_log_group" "glue" {
  name              = "/aws-glue/crawlers/${var.name_prefix}"
  retention_in_days = 90
  kms_key_id        = var.kms_key_arn
  tags              = var.common_tags
}
