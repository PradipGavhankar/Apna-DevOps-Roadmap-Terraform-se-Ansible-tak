# विवरण: यह आउटपुट उप-मॉड्यूल द्वारा बनाए गए network संसाधन लौटाता है।
# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "vpc_id" {
  value = aws_vpc.this.id
}
# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "private_subnet_ids" {
  value = [for subnet in aws_subnet.private : subnet.id]
}
