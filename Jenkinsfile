pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        IMAGE_NAME = 'ravikiranksr/kanban-dashboard'
        APP_HOST = '10.0.14.180'
        APP_CONTAINER = 'kanban-container'
        NGINX_CONFIG = '/etc/nginx/sites-available/kanban-app'
        NGINX_LINK = '/etc/nginx/sites-enabled/kanban-app'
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
                      -t "$IMAGE_NAME:$BUILD_NUMBER" \
                      -t "$IMAGE_NAME:latest" .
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

                        docker push "$IMAGE_NAME:$BUILD_NUMBER"
                        docker push "$IMAGE_NAME:latest"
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
                        set -eu

                        scp -i "$SSH_KEY" \
                          -o StrictHostKeyChecking=yes \
                          deploy/nginx-standard.conf \
                          "$SSH_USER@$APP_HOST:/tmp/kanban-nginx-standard.conf"

                        ssh -i "$SSH_KEY" \
                          -o StrictHostKeyChecking=yes \
                          "$SSH_USER@$APP_HOST" \
                          "IMAGE_NAME='$IMAGE_NAME' BUILD_NUMBER='$BUILD_NUMBER' APP_CONTAINER='$APP_CONTAINER' NGINX_CONFIG='$NGINX_CONFIG' NGINX_LINK='$NGINX_LINK' bash -s" <<'REMOTE'

                    set -euo pipefail

                    IMAGE="$IMAGE_NAME:$BUILD_NUMBER"
                    CANDIDATE="kanban-candidate"
                    ROLLBACK="${APP_CONTAINER}-rollback"
                    CONFIG="$NGINX_CONFIG"
                    LINK="$NGINX_LINK"
                    CONFIG_BACKUP="/tmp/kanban-app.nginx.rollback"

                    OLD_TARGET=""
                    if [ -L "$LINK" ]; then
                        OLD_TARGET=$(readlink "$LINK")
                    fi

                    rollback_deployment() {
                        echo "Deployment failed. Starting rollback."

                        docker rm -f "$APP_CONTAINER" 2>/dev/null || true

                        if docker container inspect "$ROLLBACK" >/dev/null 2>&1; then
                            docker rename "$ROLLBACK" "$APP_CONTAINER"
                            docker start "$APP_CONTAINER"
                        fi

                        if [ -f "$CONFIG_BACKUP" ]; then
                            sudo cp "$CONFIG_BACKUP" "$CONFIG"
                        fi

                        if [ -n "$OLD_TARGET" ]; then
                            sudo ln -sfn "$OLD_TARGET" "$LINK"
                            sudo nginx -t && sudo systemctl reload nginx
                        fi
                    }

                    echo "Pulling image: $IMAGE"
                    docker pull "$IMAGE"

                    docker rm -f "$CANDIDATE" 2>/dev/null || true

                    echo "Starting temporary candidate container."

                    docker run -d \
                        --name "$CANDIDATE" \
                        --restart unless-stopped \
                        --memory=512m \
                        --cpus=0.50 \
                        -p 127.0.0.1:18080:8080 \
                        "$IMAGE"

                    HEALTHY=false

                    for i in $(seq 1 30); do
                        STATUS=$(docker inspect \
                            --format='{{.State.Health.Status}}' \
                            "$CANDIDATE" 2>/dev/null || true)

                        if [ "$STATUS" = "healthy" ] && \
                           curl -fsS http://127.0.0.1:18080/ -o /dev/null; then
                            HEALTHY=true
                            break
                        fi

                        sleep 2
                    done

                    if [ "$HEALTHY" != "true" ]; then
                        docker logs "$CANDIDATE" || true
                        docker rm -f "$CANDIDATE" || true
                        echo "Candidate health check failed."
                        exit 1
                    fi

                    echo "Candidate is healthy."

                    docker rm -f "$ROLLBACK" 2>/dev/null || true

                    if docker container inspect "$APP_CONTAINER" >/dev/null 2>&1; then
                        docker stop "$APP_CONTAINER"
                        docker rename "$APP_CONTAINER" "$ROLLBACK"
                    fi

                    docker rm -f "$CANDIDATE"

                    if ! docker run -d \
                        --name "$APP_CONTAINER" \
                        --restart unless-stopped \
                        --memory=512m \
                        --cpus=0.50 \
                        -p 127.0.0.1:8080:8080 \
                        "$IMAGE"; then
                        rollback_deployment
                        exit 1
                    fi

                    HEALTHY=false

                    for i in $(seq 1 30); do
                        STATUS=$(docker inspect \
                            --format='{{.State.Health.Status}}' \
                            "$APP_CONTAINER" 2>/dev/null || true)

                        if [ "$STATUS" = "healthy" ] && \
                           curl -fsS http://127.0.0.1:8080/ -o /dev/null; then
                            HEALTHY=true
                            break
                        fi

                        sleep 2
                    done

                    if [ "$HEALTHY" != "true" ]; then
                        docker logs "$APP_CONTAINER" || true
                        rollback_deployment
                        exit 1
                    fi

                    echo "Production container is healthy."

                    sudo cp "$CONFIG" "$CONFIG_BACKUP"

                    if ! sudo install -m 644 \
                        /tmp/kanban-nginx-standard.conf "$CONFIG"; then
                        echo "ERROR: Failed to install Nginx configuration."
                        rollback_deployment
                        exit 1
                    fi

                    if ! sudo ln -sfn "$CONFIG" "$LINK"; then
                        echo "ERROR: Failed to update Nginx symlink."
                        rollback_deployment
                        exit 1
                    fi

                    if ! sudo nginx -t; then
                        rollback_deployment
                        exit 1
                    fi

                    if ! sudo systemctl reload nginx; then
                        rollback_deployment
                        exit 1
                    fi

                    if ! curl -fsS http://127.0.0.1/ -o /dev/null; then
                        rollback_deployment
                        exit 1
                    fi

                    docker rm -f "$ROLLBACK" 2>/dev/null || true
                    sudo rm -f "$CONFIG_BACKUP"
                    rm -f /tmp/kanban-nginx-standard.conf

                    echo "=================================="
                    echo "STANDARD DEPLOYMENT SUCCESSFUL"
                    echo "Image: $IMAGE"
                    echo "Container: $APP_CONTAINER"
                    echo "Application port: 8080"
                    echo "Application health: OK"
                    echo "=================================="
REMOTE
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'Standard CI/CD deployment completed successfully!'
        }
        failure {
            echo 'Pipeline failed. Check the console output.'
        }
    }
}
