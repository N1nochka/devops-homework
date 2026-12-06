output "jenkins_namespace" {
  value = kubernetes_namespace.jenkins.metadata[0].name
}

output "jenkins_agent_role_arn" {
  value = aws_iam_role.jenkins_agent.arn
}

output "jenkins_admin_password_command" {
  description = "Command to fetch Jenkins admin password"
  value       = "kubectl get secret -n ${kubernetes_namespace.jenkins.metadata[0].name} jenkins -o jsonpath='{.data.jenkins-admin-password}' | base64 -d"
}

output "jenkins_url_command" {
  description = "Command to get Jenkins URL (LoadBalancer hostname)"
  value       = var.service_type == "LoadBalancer" ? "kubectl get svc -n ${kubernetes_namespace.jenkins.metadata[0].name} jenkins -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'" : "kubectl port-forward -n ${kubernetes_namespace.jenkins.metadata[0].name} svc/jenkins 8080:8080"
}
