pipeline {
    agent any

    triggers {
        githubPush()
    }

    options {
        disableConcurrentBuilds()
        timeout(time: 10, unit: 'MINUTES')
    }

    environment {
        IMAGE      = 'hadiyamuradhadi/libratrack-web'
        KUBECONFIG = '/var/lib/jenkins/.kube/config'
    }

    stages {
        stage('Check delay') {
            steps {
                sh '''
                    DELAY=$(tr -d '[:space:]' < RESPONSE_DELAY)
                    echo "RESPONSE_DELAY is $DELAY second(s)"
                    echo "$DELAY" | grep -Eq '^[0-9]+([.][0-9]+)?$'
                '''
            }
        }

        stage('Build image') {
            steps {
                sh 'docker build -t "$IMAGE:$BUILD_NUMBER" -t "$IMAGE:latest" .'
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub',
                                                  usernameVariable: 'HUB_USER',
                                                  passwordVariable: 'HUB_TOKEN')]) {
                    sh '''
                        echo "$HUB_TOKEN" | docker login -u "$HUB_USER" --password-stdin
                        docker push "$IMAGE:$BUILD_NUMBER"
                        docker push "$IMAGE:latest"
                    '''
                }
            }
            post {
                always {
                    sh 'docker logout'
                }
            }
        }

        stage('Set alert receiver') {
            steps {
                // Alerts about this version go to the author of the commit
                sh 'bash monitoring/set-alert-receiver.sh "$(git log -1 --pretty=format:%ae)"'
            }
        }

        stage('Roll out on K3s') {
            steps {
                sh '''
                    kubectl set image deployment/libratrack-web web="$IMAGE:$BUILD_NUMBER"
                    kubectl rollout status deployment/libratrack-web --timeout=300s
                    kubectl get pods -o wide
                '''
            }
        }
    }
}
