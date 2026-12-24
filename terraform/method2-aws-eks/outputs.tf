output "monitoring_namespace" {
  description = "Namespace where kube-prometheus-stack is deployed"
  value       = kubernetes_namespace.monitoring.metadata[0].name
}

output "helm_release_status" {
  description = "Deployment status of the kube-prometheus-stack Helm release"
  value       = helm_release.kube_prometheus_stack.status
}
