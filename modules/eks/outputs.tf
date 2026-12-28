output "cluster_name" {
  value = aws_eks_cluster.this.name
  # Anything that uses the name also waits for the pre-compute add-ons
  depends_on = [aws_eks_addon.pre]
}

output "cluster_version" {
  value = aws_eks_cluster.this.version
}

output "cluster_endpoint" {
  value = aws_eks_cluster.this.endpoint
}

output "cluster_ca_certificate" {
  description = "Base64-encoded cluster CA."
  value       = aws_eks_cluster.this.certificate_authority[0].data
}

output "cluster_security_group_id" {
  description = "Security group EKS created; attached to control-plane ENIs and managed nodes."
  value       = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
}

output "oidc_issuer_url" {
  description = "Only needed if you later choose IRSA instead of Pod Identity."
  value       = aws_eks_cluster.this.identity[0].oidc[0].issuer
}
