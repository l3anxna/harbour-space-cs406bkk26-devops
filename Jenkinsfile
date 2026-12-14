pipeline {
  agent any
  tools { go "1.27.3" }
  environment { EC2_HOST = "3.26.74.182" }
  stages {
    stage('Test') { steps { sh 'go test ./...' } }
    stage('Build') {
      steps { sh 'CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o main .' }
    }
    stage('Deploy to EC2') {
      steps {
        withCredentials([sshUserPrivateKey(credentialsId: 'ec2-key', keyFileVariable: 'KEY', usernameVariable: 'SSH_USER')]) {
          sh '''
            OPTS="-i $KEY -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=20"
            scp $OPTS main $SSH_USER@$EC2_HOST:/tmp/main
            ssh $OPTS $SSH_USER@$EC2_HOST 'bash -s' <<'EOF'
set -e
sudo install -m 755 /tmp/main /usr/local/bin/main
sudo tee /etc/systemd/system/main.service >/dev/null <<'UNIT'
[Unit]
Description=CS406BKK application
After=network.target

[Service]
ExecStart=/usr/local/bin/main
Restart=on-failure

[Install]
WantedBy=multi-user.target
UNIT
sudo systemctl daemon-reload
sudo systemctl enable main
sudo systemctl restart main
sleep 2
systemctl is-active main
EOF
          '''
        }
      }
    }
  }
}
