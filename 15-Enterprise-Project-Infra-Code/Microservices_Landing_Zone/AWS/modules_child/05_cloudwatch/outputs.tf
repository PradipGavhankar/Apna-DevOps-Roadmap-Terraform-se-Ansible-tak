# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "log_group_name" {
  value = aws_cloudwatch_log_group.eks.name
}
