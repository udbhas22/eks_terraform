output "release_name" {
  value = helm_release.this.name
}

output "namespace" {
  value = var.namespace
}

output "get_url_command" {
  description = "Run after apply to print the ALB address."
  value       = "kubectl get ingress ${var.name} -n ${var.namespace} -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'"
}
