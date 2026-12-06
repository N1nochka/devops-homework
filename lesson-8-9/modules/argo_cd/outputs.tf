output "argocd_namespace" {
  value = kubernetes_namespace.argocd.metadata[0].name
}

output "argocd_admin_password_command" {
  description = "Command to fetch Argo CD initial admin password"
  value       = "kubectl -n ${kubernetes_namespace.argocd.metadata[0].name} get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d"
}

output "argocd_url_command" {
  description = "Command to get Argo CD URL"
  value       = var.service_type == "LoadBalancer" ? "kubectl get svc -n ${kubernetes_namespace.argocd.metadata[0].name} argocd-server -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'" : "kubectl port-forward -n ${kubernetes_namespace.argocd.metadata[0].name} svc/argocd-server 8080:443"
}
