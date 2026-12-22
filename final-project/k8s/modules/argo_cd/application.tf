resource "time_sleep" "wait_for_argocd_crds" {
  depends_on      = [helm_release.argocd]
  create_duration = "30s"
}

resource "helm_release" "argo_apps" {
  name       = "argo-apps"
  namespace  = "argocd"
  chart      = "${path.module}/charts"
  depends_on = [time_sleep.wait_for_argocd_crds]
}
