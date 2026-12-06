# --- Namespace для Argo CD ---
resource "kubernetes_namespace" "argocd" {
  metadata {
    name = var.namespace
  }
}

# --- Namespace для Django-приложения ---
resource "kubernetes_namespace" "app" {
  metadata {
    name = var.app_namespace
  }
}

# --- Argo CD Helm release ---
resource "helm_release" "argocd" {
  name       = "argocd"
  namespace  = kubernetes_namespace.argocd.metadata[0].name
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = var.chart_version
  timeout    = 900

  values = [
    templatefile("${path.module}/values.yaml", {
      service_type = var.service_type
    })
  ]
}

# --- App-of-apps: чарт с Application + Repository ---
resource "helm_release" "argocd_apps" {
  name      = "argocd-apps"
  namespace = kubernetes_namespace.argocd.metadata[0].name
  chart     = "${path.module}/charts"
  timeout   = 300

  values = [
    yamlencode({
      applications = [
        {
          name                 = "django-app"
          namespace            = kubernetes_namespace.argocd.metadata[0].name
          project              = "default"
          repoURL              = var.git_repo_url
          targetRevision       = var.git_target_revision
          path                 = var.git_chart_path
          destinationServer    = "https://kubernetes.default.svc"
          destinationNamespace = kubernetes_namespace.app.metadata[0].name
          syncPolicy           = "automated"
        }
      ]
      repositories = [
        {
          name     = "devops-homework"
          url      = var.git_repo_url
          type     = "git"
          insecure = false
        }
      ]
    })
  ]

  depends_on = [helm_release.argocd]
}
