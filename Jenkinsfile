pipeline {
    agent any
    tools { go "1.27.3" }
    stages {
        stage('Test') {
            steps { sh "go test ./..." }
        }
        stage('Build') {
            steps { sh "go build main.go" }
        }
        stage('Deploy') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'target-ssh', keyFileVariable: 'SSH_KEY', usernameVariable: 'SSH_USER')]) {
                    sh 'ansible-playbook -i hosts.ini --private-key=$SSH_KEY --user=$SSH_USER playbook.yml'
                }
            }
        }
        stage('Health check') {
            steps {
                sh '''
                    for i in $(seq 1 10); do
                        curl -fsS http://target:4444/ | grep -q Hello && exit 0
                        sleep 2
                    done
                    exit 1
                '''
            }
        }
    }
}
