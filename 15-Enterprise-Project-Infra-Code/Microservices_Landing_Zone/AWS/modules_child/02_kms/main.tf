# विवरण: यह संसाधन cluster और logs के लिए rotating encryption key बनाता है।
# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "aws_kms_key" "this" {
  description             = "KMS key for ${var.name_prefix}"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  tags                    = var.common_tags
}
