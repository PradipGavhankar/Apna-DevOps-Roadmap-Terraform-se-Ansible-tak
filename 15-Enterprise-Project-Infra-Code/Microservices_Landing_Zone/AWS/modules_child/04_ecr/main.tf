# विवरण: यह संसाधन माइक्रोसर्विस Docker image के लिए सुरक्षित registry बनाता है।
# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "aws_ecr_repository" "services" {
  for_each             = toset(["api", "orders", "payments", "notifications"])
  name                 = "${var.name_prefix}-${each.key}"
  image_tag_mutability = "IMMUTABLE"

  encryption_configuration {
    encryption_type = "KMS"
    kms_key         = var.kms_key_arn
  }

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = var.common_tags
}
