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
                withCredentials([sshUserPrivateKey(credentialsId: 'target-ssh', keyFileVariable: 'KEY', usernameVariable: 'SSH_USER')]) {
                    sh '''
                        OPTS="-i $KEY -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes"
                        scp $OPTS main $SSH_USER@target:/tmp/myapp.new
                        ssh $OPTS $SSH_USER@target "sudo install -m 755 /tmp/myapp.new /usr/local/bin/myapp && sudo systemctl restart myapp"
                    '''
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
