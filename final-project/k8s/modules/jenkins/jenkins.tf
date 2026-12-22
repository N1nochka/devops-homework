resource "aws_iam_role" "jenkins_agent" {
  name = "jenkins-agent-irsa"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = var.oidc_provider_arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = { StringEquals = { "${var.oidc_issuer}:sub" = "system:serviceaccount:jenkins:jenkins-agent" } }
    }]
  })
}

resource "aws_iam_role_policy" "jenkins_agent_ecr" {
  role = aws_iam_role.jenkins_agent.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = ["ecr:GetAuthorizationToken"], Resource = "*" },
      { Effect = "Allow", Action = [
        "ecr:BatchCheckLayerAvailability", "ecr:PutImage", "ecr:InitiateLayerUpload",
        "ecr:UploadLayerPart", "ecr:CompleteLayerUpload", "ecr:BatchGetImage", "ecr:GetDownloadUrlForLayer"
      ], Resource = var.ecr_repo_arn }
    ]
  })
}

resource "helm_release" "jenkins" {
  name             = "jenkins"
  namespace        = "jenkins"
  create_namespace = true
  repository       = "https://charts.jenkins.io"
  chart            = "jenkins"
  version          = "5.8.26"
  timeout          = 600

  values = [<<-YAML
    controller:
      serviceType: ClusterIP
      image:
        tag: "2.528.1-jdk17"
      installPlugins:
        - kubernetes
        - workflow-aggregator
        - configuration-as-code
        - job-dsl
        - git
        - credentials-binding
        - pipeline-stage-view
        - ws-cleanup
      JCasC:
        configScripts:
          jobs: |
            jobs:
              - script: |
                  pipelineJob('django-cicd') {
                    definition {
                      cpsScm {
                        scm {
                          git {
                            remote {
                              url('https://github.com/N1nochka/devops-homework.git')
                              credentials('github-https')
                            }
                            branch('*/final-project')
                          }
                        }
                        scriptPath('final-project/Jenkinsfile')
                        lightweight()
                      }
                    }
                  }
      podSecurityContext:
        runAsUser: 0
        fsGroup: 0
      initContainerEnv:
        - name: METHOD
          value: "LIST"

    serviceAccount:
      create: true
      name: jenkins

    serviceAccountAgent:
      create: false
      name: jenkins-agent

    agent:
      useDefaultServiceAccount: false
      serviceAccount: jenkins-agent

    sidecars:
      configAutoReload:
        enabled: false
  YAML
  ]
}

resource "kubernetes_service_account" "jenkins_agent" {
  metadata {
    name      = "jenkins-agent"
    namespace = "jenkins"
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.jenkins_agent.arn
    }
  }
  depends_on = [helm_release.jenkins]
}
