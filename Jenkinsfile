pipeline {
    agent {
        kubernetes {
            label 'kaniko'
            yaml '''
apiVersion: v1
kind: Pod
spec:
  containers:
  - name: kaniko
    image: gcr.io/kaniko-project/executor:debug
    command: ["/busybox/cat"]
    tty: true
    volumeMounts:
    - name: kaniko-secret
      mountPath: /kaniko/.docker
  - name: git
    image: alpine/git:latest
    command: ["/bin/sh", "-c"]
    args: ["cat"]
    tty: true
  - name: yq
    image: mikefarah/yq:latest
    command: ["/bin/sh", "-c"]
    args: ["cat"]
    tty: true
  volumes:
  - name: kaniko-secret
    secret:
      secretName: aws-ecr-credentials
'''
        }
    }
    environment {
        ECR_REPO = "150444860377.dkr.ecr.us-west-2.amazonaws.com/lesson-8-9-ecr"
        IMAGE_TAG = "${BUILD_NUMBER}"
    }
    stages {
        stage('Build and Push') {
            steps {
                container('kaniko') {
                    sh '''
                    /kaniko/executor \
                      --context=git://github.com/N1nochka/devops-homework.git#lesson-7 \
                      --context-sub-path=django_docker \
                      --dockerfile=Dockerfile \
                      --destination=${ECR_REPO}:${IMAGE_TAG} \
                      --cache=true
                    '''
                }
            }
        }
        stage('Update Helm Values') {
            steps {
                withCredentials([string(credentialsId: 'github-token', variable: 'GITHUB_TOKEN')]) {
                    container('git') {
                        sh 'git clone https://${GITHUB_TOKEN}@github.com/N1nochka/django-app-values.git values-repo'
                        dir('values-repo') {
                            container('yq') {
                                sh "yq e '.image.tag = \"${IMAGE_TAG}\"' -i values.yaml"
                            }
                            sh '''
                            git config user.email "jenkins@example.com"
                            git config user.name "Jenkins"
                            git add values.yaml
                            git commit -m "Update image tag to ${IMAGE_TAG}"
                            git push origin main
                            '''
                        }
                    }
                }
            }
        }
    }
}
