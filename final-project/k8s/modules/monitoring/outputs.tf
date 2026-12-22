output "grafana_service" {
  value = "kube-prometheus-stack-grafana.monitoring.svc.cluster.local"
}

output "prometheus_service" {
  value = "kube-prometheus-stack-prometheus.monitoring.svc.cluster.local"
}
