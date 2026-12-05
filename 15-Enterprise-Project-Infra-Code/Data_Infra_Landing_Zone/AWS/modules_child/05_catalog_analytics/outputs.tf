output "catalog_name" { value = aws_glue_catalog_database.data.name }
output "crawler_name" { value = aws_glue_crawler.data.name }
output "workgroup_name" { value = aws_athena_workgroup.analytics.name }
