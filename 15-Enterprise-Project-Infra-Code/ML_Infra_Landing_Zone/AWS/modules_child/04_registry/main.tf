# यह जाँच और अटल नामों वाला छवि भंडार बनाता है।
resource "aws_ecr_repository" "this" {
  name                 = var.repository_name
  image_tag_mutability = "IMMUTABLE"
  force_delete         = false
  image_scanning_configuration { scan_on_push = true }
  encryption_configuration {
    encryption_type = "KMS"
    kms_key         = var.key_arn
  }
  tags = var.tags
}
resource "aws_ecr_lifecycle_policy" "this" {
  repository = aws_ecr_repository.this.name
  policy     = jsonencode({ rules = [{ rulePriority = 1, description = "पुरानी अनटैग्ड छवियाँ सीमित करें", selection = { tagStatus = "untagged", countType = "imageCountMoreThan", countNumber = 20 }, action = { type = "expire" } }] })
}
