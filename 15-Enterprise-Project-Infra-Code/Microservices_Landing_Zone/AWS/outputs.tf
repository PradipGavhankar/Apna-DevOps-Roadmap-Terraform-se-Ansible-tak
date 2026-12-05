# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "vpc_id" {
  value = module.gcp_vpc.vpc_id
}

# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "eks_cluster_name" {
  value = module.eks.cluster_name
}

# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "eks_cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "ecr_repository_urls" {
  value = module.ecr.repository_urls
}
