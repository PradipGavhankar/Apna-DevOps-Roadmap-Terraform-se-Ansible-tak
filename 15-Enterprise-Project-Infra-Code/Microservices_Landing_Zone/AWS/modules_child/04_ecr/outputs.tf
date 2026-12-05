# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "repository_urls" {
  value = { for name, repository in aws_ecr_repository.services : name => repository.repository_url
  }
}
