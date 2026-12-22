module "monitoring" {
  source = "./modules/monitoring"

  depends_on = [
    kubernetes_storage_class.gp3
  ]
}
