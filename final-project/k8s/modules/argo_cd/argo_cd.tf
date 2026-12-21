resource "helm_release" "argocd" {
  name             = "argocd"
  namespace        = "argocd"
  create_namespace = true
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "7.7.11"
  timeout          = 600

  values = [<<-YAML
    server:
      service:
        type: ClusterIP
    configs:
      params:
        server.insecure: true
  YAML
  ]
}
