output "jenkins_url" { value = "http://jenkins.jenkins.svc.cluster.local:8080" }
output "role_arn"    { value = aws_iam_role.jenkins_agent.arn }
