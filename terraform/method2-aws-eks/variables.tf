variable "monitoring_namespace" {
  description = "Kubernetes namespace for kube-prometheus-stack"
  type        = string
  default     = "monitoring"
}

variable "grafana_admin_password" {
  description = "Admin password for Grafana UI"
  type        = string
  sensitive   = true
}

variable "prometheus_retention" {
  description = "Metric retention period for Prometheus TSDB"
  type        = string
  default     = "15d"
}
