pipeline {
    agent any

    stages {
        stage('Setup') {
            steps {
                sh '''
                python3 -m venv venv
                venv/bin/pip install --upgrade pip
                venv/bin/pip install -r requirements.txt
                '''
            }
        }

        stage('Tests unitaires') {
            steps {
                sh 'venv/bin/python -m pytest tests/'
            }
        }

        stage('SAST - Bandit') {
            steps {
                sh 'venv/bin/bandit -r src/ -ll'
            }
        }

        stage('Secrets Scan - Gitleaks') {
            steps {
                sh 'gitleaks detect --no-git -s src -v'
            }
        }

        stage('Docker Build + Scan') {
  	    steps {
      		sh '''
                docker build -t mon_app:latest .
                trivy image --skip-db-update --skip-java-db-update --severity HIGH,CRITICAL --exit-code 0 mon_app:latest
                '''
            }
        }

        stage('DAST - OWASP ZAP') {
            steps {
                sh '''
                venv/bin/python src/app.py > app.log 2>&1 &
                echo $! > app.pid
                sleep 5
                /opt/zaproxy/zap.sh -cmd -quickurl http://localhost:5000 -quickout $WORKSPACE/rapport_zap.html || true
                kill $(cat app.pid) || true
                '''
            }
        }

        stage('Clean') {
            steps {
                sh 'rm -rf venv app.pid app.log'
            }
        }
    }

    post {
        always {
            archiveArtifacts artifacts: 'rapport_zap.html', allowEmptyArchive: true
        }
        success {
            echo "Pipeline DevSecOps réussi"
        }
        failure {
            echo "Pipeline échoué - faille détectée"
        }
    }
}