pipeline {
    agent any
    tools { go "1.27.3" }
    environment { IMAGE = "docker.io/l3anxnarm/cs406-app:${BUILD_NUMBER}" }
    stages {
        stage('Test') {
            steps { sh "go test ./..." }
        }
        stage('Build image') {
            steps { sh 'docker build -t "$IMAGE" .' }
        }
        stage('Push image') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub', usernameVariable: 'HUB_USER', passwordVariable: 'HUB_TOKEN')]) {
                    sh '''
                    set +x
                    printf '%s' "$HUB_TOKEN" | docker login --username "$HUB_USER" --password-stdin
                    docker push "$IMAGE"
                    docker logout
                    '''
                }
            }
        }
        stage('Deploy') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'target-ssh', keyFileVariable: 'SSH_KEY', usernameVariable: 'SSH_USER')]) {
                    sh '''
                    ssh -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes -i "$SSH_KEY" "$SSH_USER@docker" "docker pull $IMAGE && (docker rm -f cs406-app || true) && docker run -d --name cs406-app -p 4444:4444 $IMAGE"
                    '''
                }
            }
        }
        stage('Health check') {
            steps {
                sh '''
                for i in $(seq 1 10); do
                curl -fsS http://docker:4444/ | grep -q Hello && exit 0
                sleep 2
                done
                exit 1
                '''
            }
        }
    }
}
