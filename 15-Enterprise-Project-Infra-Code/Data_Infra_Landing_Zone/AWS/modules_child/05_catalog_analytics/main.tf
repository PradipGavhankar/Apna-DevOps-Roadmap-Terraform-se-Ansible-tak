# यह Glue catalog और हाथ से चलाया जाने वाला crawler बनाता है।
resource "aws_glue_catalog_database" "data" {
  name        = var.catalog_name
  description = "${var.name_prefix} data lake catalog"
}

resource "aws_glue_crawler" "data" {
  name          = "${var.name_prefix}-crawler"
  database_name = aws_glue_catalog_database.data.name
  role          = var.glue_role_arn
  s3_target { path = "s3://${var.bucket_name}/raw/" }
  schema_change_policy {
    delete_behavior = "LOG"
    update_behavior = "UPDATE_IN_DATABASE"
  }
  tags = var.common_tags
}

# यह Athena के नतीजे उसी कूटबद्ध भंडार में रखता है।
resource "aws_athena_workgroup" "analytics" {
  name = "${var.name_prefix}-analytics"
  configuration {
    enforce_workgroup_configuration    = true
    publish_cloudwatch_metrics_enabled = true
    result_configuration {
      output_location = "s3://${var.bucket_name}/athena-results/"
      encryption_configuration {
        encryption_option = "SSE_KMS"
        kms_key_arn       = var.kms_key_arn
      }
    }
  }
  tags = var.common_tags
}
