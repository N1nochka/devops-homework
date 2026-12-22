data "terraform_remote_state" "base" {
  backend = "s3"

  config = {
    bucket = "final-tf-state-41b09b43"
    key    = "final/terraform.tfstate"
    region = "eu-north-1"
  }
}

resource "kubernetes_namespace" "django" {
  metadata { name = "django" }
}

resource "kubernetes_namespace" "monitoring" {
  metadata { name = "monitoring" }
}

resource "kubernetes_secret" "django_db" {
  metadata {
    name      = "django-db-secret"
    namespace = kubernetes_namespace.django.metadata[0].name
  }
  data = {
    DB_NAME     = "django"
    DB_USER     = "django"
    DB_PASSWORD = var.db_password
    DB_HOST     = data.terraform_remote_state.base.outputs.db_endpoint
    DB_PORT     = tostring(data.terraform_remote_state.base.outputs.db_port)
  }
}

resource "kubernetes_secret" "grafana_admin" {
  metadata {
    name      = "grafana-admin-secret"
    namespace = kubernetes_namespace.monitoring.metadata[0].name
  }
  data = {
    "admin-user"     = "admin"
    "admin-password" = var.grafana_admin_password
  }
}
