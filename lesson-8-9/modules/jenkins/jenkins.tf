# --- Namespace ---
resource "kubernetes_namespace" "jenkins" {
  metadata {
    name = var.namespace
  }
}

# --- OIDC provider (существующий, читаем) ---
data "aws_eks_cluster" "this" {
  name = var.cluster_name
}

locals {
  oidc_issuer   = data.aws_eks_cluster.this.identity[0].oidc[0].issuer
  oidc_provider = replace(local.oidc_issuer, "https://", "")
}

# --- IRSA IAM role для Jenkins-агента ---
data "aws_iam_policy_document" "jenkins_agent_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${local.oidc_provider}"]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider}:sub"
      values   = ["system:serviceaccount:${var.namespace}:jenkins-agent"]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

data "aws_caller_identity" "current" {}

resource "aws_iam_role" "jenkins_agent" {
  name               = "jenkins-agent-ecr-role"
  assume_role_policy = data.aws_iam_policy_document.jenkins_agent_assume.json
}

data "aws_iam_policy_document" "jenkins_agent_ecr" {
  statement {
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
      "ecr:PutImage",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
    ]
    resources = [var.ecr_repo_arn]
  }
}

resource "aws_iam_role_policy" "jenkins_agent_ecr" {
  name   = "jenkins-agent-ecr-policy"
  role   = aws_iam_role.jenkins_agent.id
  policy = data.aws_iam_policy_document.jenkins_agent_ecr.json
}

# --- ServiceAccount для агента (IRSA аннотация) ---
resource "kubernetes_service_account" "jenkins_agent" {
  metadata {
    name      = "jenkins-agent"
    namespace = kubernetes_namespace.jenkins.metadata[0].name
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.jenkins_agent.arn
    }
  }
}

# --- Jenkins Helm release ---
resource "helm_release" "jenkins" {
  name       = "jenkins"
  namespace  = kubernetes_namespace.jenkins.metadata[0].name
  repository = "https://charts.jenkins.io"
  chart      = "jenkins"
  version    = var.chart_version
  timeout    = 900

  values = [
    templatefile("${path.module}/values.yaml", {
      service_type = var.service_type
    })
  ]

  depends_on = [
    kubernetes_service_account.jenkins_agent,
  ]
}
