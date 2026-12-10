pipeline {
  agent any
  tools { go "1.27.3" }
  environment { IMAGE = "ttl.sh/l3anxna-cs406-${BUILD_NUMBER}:2h" }
  stages {
    stage('Test') { steps { sh "go test ./..." } }
    stage('Build image') { steps { sh 'docker build -t "$IMAGE" .' } }
    stage('Push image') { steps { sh 'docker push "$IMAGE"' } }
    stage('Deploy') {
      steps {
        withKubeConfig(credentialsId: 'k8s-token', serverUrl: 'https://kubernetes:6443') {
          sh '''
            sed "s|IMAGE_PLACEHOLDER|$IMAGE|" k8s/pod.yaml > pod-rendered.yaml
            kubectl --insecure-skip-tls-verify delete pod myapp --ignore-not-found
            kubectl --insecure-skip-tls-verify apply -f pod-rendered.yaml -f k8s/service.yaml
            kubectl --insecure-skip-tls-verify wait --for=condition=Ready pod/myapp --timeout=90s
          '''
        }
      }
    }
  }
}
