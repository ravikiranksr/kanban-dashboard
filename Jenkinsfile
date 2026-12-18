pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        IMAGE_NAME = 'ravikiranksr/kanban-dashboard'
        APP_HOST = '10.0.14.180'
        NGINX_CONFIG = '/etc/nginx/sites-available/kanban-bluegreen'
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

        stage('Blue-Green Deployment') {
            steps {
                withCredentials([sshUserPrivateKey(
                    credentialsId: 'app-server-ssh',
                    keyFileVariable: 'SSH_KEY',
                    usernameVariable: 'SSH_USER'
                )]) {
                    sh '''
                        set -eu

                        ssh -i "$SSH_KEY" \
                          -o StrictHostKeyChecking=yes \
                          "$SSH_USER@$APP_HOST" \
                          "IMAGE_NAME='$IMAGE_NAME' BUILD_NUMBER='$BUILD_NUMBER' NGINX_CONFIG='$NGINX_CONFIG' bash -s" <<'REMOTE'
                    set -euo pipefail

                    CONFIG="$NGINX_CONFIG"

                    ACTIVE_PORT=$(awk '/server 127[.]0[.]0[.]1:/ {
                        sub(/.*:/, "")
                        sub(/;.*/, "")
                        print
                        exit
                    }' "$CONFIG")

                    if [ "$ACTIVE_PORT" = "8081" ]; then
                        ACTIVE_SLOT="Blue"
                        TARGET_SLOT="Green"
                        TARGET_PORT="8082"
                        TARGET_CONTAINER="kanban-green"
                    elif [ "$ACTIVE_PORT" = "8082" ]; then
                        ACTIVE_SLOT="Green"
                        TARGET_SLOT="Blue"
                        TARGET_PORT="8081"
                        TARGET_CONTAINER="kanban-blue"
                    else
                        echo "ERROR: Cannot identify active Nginx slot."
                        exit 1
                    fi

                    echo "Current active slot: $ACTIVE_SLOT"
                    echo "Deploying to inactive slot: $TARGET_SLOT"

                    docker pull "$IMAGE_NAME:$BUILD_NUMBER"

                    docker rm -f "$TARGET_CONTAINER" || true

                    docker run -d \
                        --name "$TARGET_CONTAINER" \
                        --restart unless-stopped \
                        --memory=512m \
                        --cpus=0.50 \
                        -p "127.0.0.1:$TARGET_PORT:8080" \
                        "$IMAGE_NAME:$BUILD_NUMBER"

                    HEALTHY=false

                    for i in $(seq 1 30); do
                        STATUS=$(docker inspect \
                            --format='{{.State.Health.Status}}' \
                            "$TARGET_CONTAINER" 2>/dev/null || true)

                        if [ "$STATUS" = "healthy" ]; then
                            if curl -fsS "http://127.0.0.1:$TARGET_PORT/" \
                                -o /dev/null; then
                                HEALTHY=true
                                break
                            fi
                        fi

                        sleep 2
                    done

                    if [ "$HEALTHY" != "true" ]; then
                        echo "ERROR: New deployment failed health checks."
                        docker logs "$TARGET_CONTAINER" || true
                        docker rm -f "$TARGET_CONTAINER" || true
                        exit 1
                    fi

                    echo "New $TARGET_SLOT deployment is healthy."

                    sudo cp "$CONFIG" "${CONFIG}.rollback"

                    if [ "$TARGET_PORT" = "8081" ]; then
                        sudo sed -i 's/127.0.0.1:8082/127.0.0.1:8081/' "$CONFIG"
                    else
                        sudo sed -i 's/127.0.0.1:8081/127.0.0.1:8082/' "$CONFIG"
                    fi

                    if ! sudo nginx -t; then
                        echo "ERROR: Nginx configuration test failed."
                        sudo cp "${CONFIG}.rollback" "$CONFIG"
                        exit 1
                    fi

                    if ! sudo systemctl reload nginx; then
                        echo "ERROR: Nginx reload failed. Rolling back."
                        sudo cp "${CONFIG}.rollback" "$CONFIG"
                        sudo nginx -t && sudo systemctl reload nginx
                        exit 1
                    fi

                    if ! curl -fsS http://127.0.0.1/ -o /dev/null; then
                        echo "ERROR: Application verification failed. Rolling back."
                        sudo cp "${CONFIG}.rollback" "$CONFIG"
                        sudo nginx -t && sudo systemctl reload nginx
                        exit 1
                    fi

                    sudo rm -f "${CONFIG}.rollback"

                    echo "=================================="
                    echo "BLUE-GREEN DEPLOYMENT SUCCESSFUL"
                    echo "Previous active slot: $ACTIVE_SLOT"
                    echo "New active slot: $TARGET_SLOT"
                    echo "Active port: $TARGET_PORT"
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
            echo 'Blue-Green CI/CD pipeline completed successfully!'
        }
        failure {
            echo 'Pipeline failed. Check the console output.'
        }
    }
}
