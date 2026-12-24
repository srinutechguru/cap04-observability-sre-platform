output "created_namespaces" {
  description = "List of Terraform-managed Kubernetes namespaces for cap04-observability-sre-platform"
  value       = [for ns in kubernetes_namespace.cap04_envs : ns.metadata[0].name]
}
