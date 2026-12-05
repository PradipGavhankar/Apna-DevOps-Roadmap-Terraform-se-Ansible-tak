# विवरण: यह संसाधन EKS control plane logs के लिए encrypted log retention बनाता है।
# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "aws_cloudwatch_log_group" "eks" {
  name              = "/aws/eks/${var.name_prefix}/cluster"
  retention_in_days = 30
  kms_key_id        = var.kms_key_arn
  tags              = var.common_tags
}
