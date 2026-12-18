
pipeline {
    agent any

    options {
        timestamps()
    }

    environment {
        IMAGE_NAME = 'ravikiranksr/kanban-dashboard'
        APP_HOST = '10.0.14.180'
        APP_CONTAINER = 'kanban-container'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Install, Lint and Build') {
            steps {
                sh '''
                    docker pull node:22-alpine

                    docker run --rm \
                      -v "$WORKSPACE:/app" \
                      -w /app \
                      node:22-alpine \
                      sh -c "npm ci && npm run lint && npm run build"
                '''
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build \
                      -t $IMAGE_NAME:$BUILD_NUMBER \
                      -t $IMAGE_NAME:latest .
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-creds',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_TOKEN'
                )]) {
                    sh '''
                        set +x
                        echo "$DOCKER_TOKEN" | docker login \
                          -u "$DOCKER_USER" --password-stdin

                        docker push $IMAGE_NAME:$BUILD_NUMBER
                        docker push $IMAGE_NAME:latest
                        docker logout
                    '''
                }
            }
        }

        stage('Deploy to Application EC2') {
            steps {
                withCredentials([sshUserPrivateKey(
                    credentialsId: 'app-server-ssh',
                    keyFileVariable: 'SSH_KEY',
                    usernameVariable: 'SSH_USER'
                )]) {
                    sh '''
                        ssh -i "$SSH_KEY" \
                          -o StrictHostKeyChecking=yes \
                          "$SSH_USER@$APP_HOST" \
                          "set -e
                           docker pull $IMAGE_NAME:$BUILD_NUMBER
                           docker rm -f $APP_CONTAINER || true
                           docker run -d \
                             --name $APP_CONTAINER \
                             --restart unless-stopped \
                             --memory=512m \
                             --cpus=0.50 \
                             -p 8080:8080 \
                             $IMAGE_NAME:$BUILD_NUMBER

                           for i in \\$(seq 1 30); do
                             status=\\$(docker inspect \
                               --format='{{.State.Health.Status}}' \
                               $APP_CONTAINER 2>/dev/null || true)

                             if [ \\"\\$status\\" = healthy ]; then
                               echo 'Application is healthy'
                               exit 0
                             fi

                             sleep 2
                           done

                           docker logs $APP_CONTAINER
                           exit 1"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'CI/CD pipeline completed successfully!'
        }
        failure {
            echo 'Pipeline failed. Check the console output.'
        }
    }
}

