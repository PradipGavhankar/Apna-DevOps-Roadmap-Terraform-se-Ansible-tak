# यह सेवा की गतिविधि और चलने के अभिलेख सुरक्षित रखता है।
resource "aws_cloudwatch_log_group" "this" {
  name              = "/aws/sagemaker/studio"
  retention_in_days = var.retention_days
  kms_key_id        = var.key_arn
  tags              = var.tags
}
