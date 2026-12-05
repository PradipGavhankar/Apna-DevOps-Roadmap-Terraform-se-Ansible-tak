# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "cluster_name" {
  value = aws_eks_cluster.this.name
}
# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "cluster_endpoint" {
  value = aws_eks_cluster.this.endpoint
}
