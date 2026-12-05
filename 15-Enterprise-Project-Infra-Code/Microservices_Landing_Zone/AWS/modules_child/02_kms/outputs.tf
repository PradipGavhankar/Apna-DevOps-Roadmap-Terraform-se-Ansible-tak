# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "kms_key_arn" {
  value = aws_kms_key.this.arn
}
