# Project-02: CI/CD Pipeline using Jenkins, Docker & AWS EC2

![AWS](https://img.shields.io/badge/AWS-EC2-orange)
![Jenkins](https://img.shields.io/badge/CI%2FCD-Jenkins-red)
![Docker](https://img.shields.io/badge/Container-Docker-blue)
![Node.js](https://img.shields.io/badge/Node.js-22-green)
![React](https://img.shields.io/badge/Frontend-React-blue)
![Nginx](https://img.shields.io/badge/Web_Server-Nginx-green)
![Status](https://img.shields.io/badge/Deployment-Success-brightgreen)

## 1. Project Overview

**Project Name:** Deploy Your Code on a Docker Container using Jenkins on AWS

**Objective:** Build an automated CI/CD pipeline using Jenkins and Docker on AWS EC2 to deploy a React-based Kanban Dashboard application.

The project demonstrates how to automate application checkout, dependency installation, code validation, production build, Docker image creation, Docker Hub publishing, and deployment to a remote EC2 instance.

The deployment process uses Jenkins Pipeline and SSH to deploy the Docker container to the Application EC2 server.

### Key Features

- Automated source code checkout from GitHub.
- Dependency installation using Node.js Docker image.
- ESLint code quality validation.
- React production build using Vite.
- Multi-stage Docker image creation.
- Docker Hub image publishing.
- SSH-based remote deployment.
- Docker container health check.
- Nginx-based application serving.
- Automated deployment verification.

## 2. Project Architecture

### Architecture Diagram

```mermaid
flowchart TD
    A[Developer] --> B[GitHub Repository]
    B --> C[Jenkins EC2]
    C --> D[Git Checkout]
    D --> E[npm ci]
    E --> F[ESLint Validation]
    F --> G[Vite Production Build]
    G --> H[Docker Image Build]
    H --> I[Docker Hub]
    I --> J[SSH Deployment]
    J --> K[Application EC2]
    K --> L[Docker Container]
    L --> M[Nginx Server]
    M --> N[Kanban Dashboard]
    N --> O[Browser]
    L --> P[Docker Health Check]
```

### Application Deployment Flow

1. Source code is maintained in GitHub.
2. Jenkins retrieves the application source code.
3. Jenkins runs Node.js 22 inside a temporary Docker container.
4. Dependencies are installed using `npm ci`.
5. ESLint validates the source code.
6. Vite generates the production build.
7. Docker creates a multi-stage application image.
8. Jenkins authenticates with Docker Hub using stored credentials.
9. Docker images are pushed with build-number and `latest` tags.
10. Jenkins connects to Application EC2 using SSH.
11. Application EC2 pulls the new Docker image.
12. The previous application container is replaced.
13. The new container starts on port 8080.
14. Jenkins verifies container health before reporting success.

## 3. AWS Resources

The project uses two Ubuntu EC2 instances in AWS.

| AWS Resource | Configuration |
|---|---|
| Cloud Provider | Amazon Web Services |
| Region | Asia Pacific (Mumbai) – ap-south-1 |
| Operating System | Ubuntu 24.04 LTS |
| Jenkins EC2 | Private IP: 10.0.6.175 |
| Application EC2 | Private IP: 10.0.14.180 |
| Jenkins Port | 8080 |
| Application Port | 8080 |
| Deployment Protocol | SSH |
| Container Platform | Docker |
| Image Registry | Docker Hub |

### EC2 Instance 1 – Jenkins Server

**Hostname:** ip-10-0-6-175

**Purpose:** CI/CD automation server.

Installed software:

- Jenkins 2.580.3
- OpenJDK 21
- Docker Engine
- Docker Compose
- Docker Buildx
- Git

Jenkins is responsible for executing the complete CI/CD pipeline.

### EC2 Instance 2 – Application Server

**Hostname:** ip-10-0-14-180

**Purpose:** Host and run the containerized application.

Installed software:

- Ubuntu 24.04 LTS
- Docker Engine
- Docker CLI
- Git

Application container details:

| Configuration | Value |
|---|---|
| Container Name | kanban-container |
| Docker Image | ravikiranksr/kanban-dashboard |
| Successful Build Tag | 3 |
| Container Port | 8080 |
| Host Port | 8080 |
| Web Server | Nginx |
| Restart Policy | unless-stopped |
| Health Status | healthy |

### AWS Security Group Configuration

Recommended security group rules:

**Jenkins EC2 Security Group**

| Type | Port | Source |
|---|---:|---|
| SSH | 22 | Administrator IP |
| HTTP | 8080 | Administrator IP |

**Application EC2 Security Group**

| Type | Port | Source |
|---|---:|---|
| SSH | 22 | Jenkins EC2 security group |
| Custom TCP | 8080 | Required client IPs or load balancer |

Restrict SSH access to trusted sources. Avoid exposing Jenkins and the application to the entire internet unless required.

The Jenkins-to-Application EC2 SSH connection uses the private IP address `10.0.14.180`.

## 4. Technology Stack

| Technology | Purpose |
|---|---|
| AWS EC2 | Cloud infrastructure |
| Ubuntu | Server operating system |
| Git & GitHub | Source code management |
| Jenkins | CI/CD automation |
| Docker | Application containerization |
| Docker Hub | Container image registry |
| Node.js 22 | Build environment |
| React 18 | Frontend application |
| TypeScript | Application development |
| Vite | Frontend build tool |
| Nginx | Production web server |
| SSH | Remote deployment |

## 5. GitHub Repository Structure

Repository:

https://github.com/ravikiranksr/kanban-dashboard

Project directory:

```text
kanban-dashboard/
│
├── public/
├── src/
│
├── .dockerignore
├── .gitignore
├── Dockerfile
├── Jenkinsfile
├── nginx.conf
│
├── package.json
├── package-lock.json
├── index.html
├── eslint.config.js
├── postcss.config.js
├── tailwind.config.js
├── tsconfig.json
├── vite.config.ts
│
└── README.md
```

The `src/` directory contains the React application source code.

## 6. Application Setup

### Clone the Repository

```bash
git clone https://github.com/ravikiranksr/kanban-dashboard.git

cd kanban-dashboard
```

### Install Dependencies

```bash
npm ci
```

### Run ESLint

```bash
npm run lint
```

### Build the Application

```bash
npm run build
```

The production output is generated in:

```text
dist/
```

### Test Locally

```bash
npm run dev -- --host 0.0.0.0
```

Default Vite development port:

```text
5173
```

## 7. Docker Configuration

### Multi-Stage Dockerfile

The project uses a multi-stage Docker build.

**Build Stage:**
- Uses Node.js 22 Alpine.
- Installs application dependencies.
- Runs the production build.
- Generates static files in `dist/`.

**Production Stage:**
- Uses unprivileged Nginx Alpine.
- Copies only production build artifacts.
- Uses a custom Nginx configuration.
- Runs as a non-root user.
- Includes a Docker health check.

```dockerfile
FROM node:22-alpine AS build

WORKDIR /app

COPY package*.json ./

RUN npm ci

COPY . .

RUN npm run build

FROM nginxinc/nginx-unprivileged:alpine

COPY --from=build --chown=101:101 /app/dist/ /usr/share/nginx/html/

COPY --chown=101:101 nginx.conf /etc/nginx/conf.d/default.conf

USER 101:101

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1
```

### Nginx Configuration

The Nginx server:

- Listens on port 8080.
- Serves the React production build.
- Supports client-side routing using SPA fallback.
- Adds HTTP security headers.
- Writes access and error logs to standard output and standard error.

The actual configuration is maintained in `nginx.conf` in the repository.

### Docker Ignore Configuration

The `.dockerignore` file excludes unnecessary files from the Docker build context.

```text
node_modules/
dist/
.git/
.env
.env.*
!.env.example
*.pem
*.key
*.log
npm-debug.log*
```

### Build Docker Image Manually

```bash
docker build -t kanban-dashboard:v1 .
```

### Run Docker Container

```bash
docker run -d \
  --name kanban-container \
  --restart unless-stopped \
  -p 8080:8080 \
  kanban-dashboard:v1
```

### Verify Container

```bash
docker ps
```

```bash
docker inspect \
  --format='{{.State.Health.Status}}' \
  kanban-container
```

### Test Application

```bash
curl -I http://localhost:8080
```

Expected response:

```text
HTTP/1.1 200 OK
Server: nginx
```

## 8. Jenkins Installation and Configuration

### Jenkins Server

Jenkins is installed on the first EC2 instance.

Jenkins URL:

```text
http://<JENKINS-PUBLIC-IP>:8080
```

Java version:

```bash
java -version
```

Jenkins service verification:

```bash
sudo systemctl status jenkins
```

### Docker Installation Verification

```bash
docker --version
```

Verify Docker access for Jenkins:

```bash
sudo -u jenkins docker version
```

Jenkins user must have Docker group access.

```bash
sudo usermod -aG docker jenkins

sudo systemctl restart jenkins
```

### Jenkins Plugins

The project uses:

- Pipeline
- Git
- GitHub
- Docker Pipeline

### Jenkins Credentials

Two credentials are configured.

| Credential ID | Credential Type | Purpose |
|---|---|---|
| dockerhub-creds | Username with password | Docker Hub authentication |
| app-server-ssh | SSH Username with private key | Application EC2 deployment |

**Security:** Docker Hub access tokens and SSH private keys are stored in Jenkins Credentials. They are not stored in the GitHub repository or Jenkinsfile.

### Jenkins Pipeline Job

Job Name:

```text
kanban-dashboard-pipeline
```

Configuration:

| Setting | Value |
|---|---|
| Job Type | Pipeline |
| Definition | Pipeline script from SCM |
| SCM | Git |
| Repository | https://github.com/ravikiranksr/kanban-dashboard.git |
| Branch | */main |
| Script Path | Jenkinsfile |
| Lightweight Checkout | Enabled |

The initial build was triggered using Jenkins **Build Now**. A GitHub webhook or polling configuration can be added for automatic build triggering on every push.

## 9. Jenkinsfile – CI/CD Pipeline

The `Jenkinsfile` defines the complete automated deployment process.

### Pipeline Stages

**Stage 1 – Checkout**

Retrieves the source code from GitHub.

```groovy
stage('Checkout') {
    steps {
        checkout scm
    }
}
```

**Stage 2 – Install, Lint and Build**

Uses Node.js 22 Alpine in a temporary Docker container.

```bash
npm ci
npm run lint
npm run build
```

**Stage 3 – Build Docker Image**

Builds the production Docker image and assigns two tags:

```text
ravikiranksr/kanban-dashboard:<BUILD_NUMBER>
ravikiranksr/kanban-dashboard:latest
```

**Stage 4 – Push to Docker Hub**

Uses Jenkins credentials to authenticate and push the images.

```groovy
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
```

**Stage 5 – Deploy to Application EC2**

Uses SSH credentials to connect to Application EC2.

The pipeline:

1. Pulls the newly published Docker image.
2. Removes the existing application container.
3. Starts the new container.
4. Waits for the Docker health check.
5. Fails the build if the application does not become healthy.

**Post Actions**

Jenkins reports:

```text
CI/CD pipeline completed successfully!
```

when all stages pass.

The complete executable pipeline is maintained in the repository's `Jenkinsfile`.

## 10. SSH-Based Remote Deployment

Jenkins connects to Application EC2 using a dedicated ED25519 SSH key.

### SSH Key Generation

Executed on Jenkins EC2:

```bash
ssh-keygen -t ed25519 \
  -f ~/.ssh/kanban-deploy \
  -C "jenkins-kanban-deployment"
```

The public key is added to the Application EC2 user's:

```text
/home/ubuntu/.ssh/authorized_keys
```

### SSH Connectivity Test

```bash
ssh -i ~/.ssh/kanban-deploy \
ubuntu@10.0.14.180 \
"hostname && whoami"
```

Expected output:

```text
ip-10-0-14-180
ubuntu
```

### SSH Host Key Configuration

Jenkins must trust the Application EC2 host key.

```bash
sudo mkdir -p /var/lib/jenkins/.ssh

sudo ssh-keyscan -H 10.0.14.180 | \
sudo tee -a /var/lib/jenkins/.ssh/known_hosts

sudo chown -R jenkins:jenkins \
/var/lib/jenkins/.ssh

sudo chmod 700 /var/lib/jenkins/.ssh

sudo chmod 600 \
/var/lib/jenkins/.ssh/known_hosts
```

This allows strict SSH host verification during deployment.

## 11. Docker Hub Configuration

Docker Hub Repository:

https://hub.docker.com/r/ravikiranksr/kanban-dashboard

Image name:

```text
ravikiranksr/kanban-dashboard
```

The pipeline publishes:

```text
ravikiranksr/kanban-dashboard:<BUILD_NUMBER>
ravikiranksr/kanban-dashboard:latest
```

The successful deployment used:

```text
ravikiranksr/kanban-dashboard:3
```

Using build-number tags makes it possible to identify which application version was deployed.

## 12. Deployment Verification and Test Evidence

The first successful automated Jenkins deployment completed with build number 3.

### Jenkins Build Evidence

```text
Application is healthy

CI/CD pipeline completed successfully!

Finished: SUCCESS
```

### Application EC2 Docker Verification

Command:

```bash
docker ps
```

Actual deployment result:

```text
CONTAINER ID   IMAGE
3349decd7768   ravikiranksr/kanban-dashboard:3
```

Container status:

```text
Up 3 minutes (healthy)
```

Port mapping:

```text
0.0.0.0:8080->8080/tcp
```

Container name:

```text
kanban-container
```

### Docker Health Check

Command:

```bash
docker inspect \
--format='{{.State.Health.Status}}' \
kanban-container
```

Actual output:

```text
healthy
```

### HTTP Validation

Command:

```bash
curl -I http://localhost:8080
```

Actual response:

```text
HTTP/1.1 200 OK
Server: nginx
Content-Type: text/html
X-Content-Type-Options: nosniff
X-Frame-Options: SAMEORIGIN
Referrer-Policy: strict-origin-when-cross-origin
```

**Result:** The application was successfully deployed and verified on Application EC2.

## 13. Troubleshooting

### Issue 1 – Docker Command Not Found

**Problem:**

```text
Command 'docker' not found
```

**Solution:**

Install Docker Engine and verify:

```bash
docker --version
```

### Issue 2 – Jenkins Cannot Access Docker

**Problem:**

Jenkins cannot communicate with Docker.

**Solution:**

```bash
sudo usermod -aG docker jenkins

sudo systemctl restart jenkins

sudo -u jenkins docker ps
```

### Issue 3 – SSH Host Key Verification Failed

**Problem:**

```text
Host key verification failed.
```

**Solution:**

Add the Application EC2 host key to Jenkins user's `known_hosts`:

```bash
sudo ssh-keyscan -H 10.0.14.180 \
>> /var/lib/jenkins/.ssh/known_hosts
```

Ensure ownership and permissions are correct.

### Issue 4 – SSH Permission Denied

**Problem:**

```text
Permission denied (publickey).
```

**Possible causes:**

- Incorrect SSH username.
- Incorrect Jenkins SSH credential.
- Public key missing from `authorized_keys`.
- Incorrect `.ssh` permissions.

Verify the Jenkins credential ID and remote public key configuration.

### Issue 5 – Docker Hub Authentication Failed

**Problem:**

```text
Error response from daemon:
authentication required - incorrect username or password
```

**Solution:**

On Application EC2, remove stale Docker credentials:

```bash
docker logout
```

For a public Docker Hub image, test:

```bash
docker pull \
ravikiranksr/kanban-dashboard:3
```

For a private image, configure authentication securely using a Docker Hub access token.

### Issue 6 – Docker Container Is Not Healthy

**Problem:**

The container does not become healthy.

**Troubleshooting commands:**

```bash
docker ps -a
```

```bash
docker logs kanban-container
```

```bash
docker inspect kanban-container
```

```bash
docker inspect \
--format='{{.State.Health.Status}}' \
kanban-container
```

Check the Nginx configuration, application files, container logs, and health-check command.

### Issue 7 – Application Not Accessible

**Problem:**

Browser cannot access the application.

**Checks:**

```bash
sudo ss -tulnp | grep 8080
```

```bash
docker ps
```

```bash
curl -I http://localhost:8080
```

Verify AWS security group inbound rules and the EC2 public IP address.

### Issue 8 – Jenkins Build Fails During npm Build

**Troubleshooting:**

```bash
npm ci
npm run lint
npm run build
```

Check dependency versions, package-lock.json, and TypeScript compilation errors.

## 14. Important Linux and Docker Commands

### Jenkins Service

```bash
sudo systemctl status jenkins

sudo systemctl restart jenkins

sudo journalctl -u jenkins -f
```

### Docker Commands

```bash
docker ps

docker ps -a

docker images

docker logs kanban-container

docker inspect kanban-container

docker stats

docker system df
```

### Docker Cleanup

```bash
docker container prune

docker image prune
```

Use cleanup commands carefully, especially on production servers.

### Git Commands

```bash
git status

git add .

git commit -m "Update application"

git push origin main

git pull origin main

git log --oneline
```

## 15. Project Outcome

The project successfully demonstrates an end-to-end CI/CD workflow using GitHub, Jenkins, Docker, Docker Hub, and AWS EC2.

The Jenkins pipeline successfully:

- Retrieved source code from GitHub.
- Installed dependencies.
- Passed ESLint validation.
- Generated the production build.
- Created and pushed Docker images.
- Deployed the application remotely through SSH.
- Started the Docker container.
- Verified the container health status.
- Confirmed HTTP 200 OK from Nginx.

**Final Deployment Status: SUCCESS**

The application was running in the Docker container:

```text
Container: kanban-container
Image: ravikiranksr/kanban-dashboard:3
Port: 8080
Health: healthy
HTTP: 200 OK
```

## 16. Future Enhancements

Potential improvements for a production-grade CI/CD architecture:

- Configure GitHub webhooks for automatic pipeline triggering.
- Add Docker image vulnerability scanning.
- Add SonarQube for static code analysis.
- Use AWS Systems Manager instead of SSH for deployment.
- Use Amazon ECR instead of Docker Hub.
- Add an Application Load Balancer.
- Implement zero-downtime or rolling deployments.
- Add rollback to the previous Docker image on deployment failure.
- Integrate CloudWatch monitoring and alerts.
- Store secrets in AWS Secrets Manager.
- Add automated integration and end-to-end tests.

## 17. Author and Repository

**GitHub:** https://github.com/ravikiranksr

**Project Repository:** https://github.com/ravikiranksr/kanban-dashboard

**Docker Hub:** https://hub.docker.com/r/ravikiranksr/kanban-dashboard

---

*This project was implemented as a hands-on DevOps exercise to demonstrate CI/CD automation, Docker containerization, Jenkins pipeline configuration, and application deployment on AWS EC2.*

## CI/CD Webhook Test
GitHub push automatically triggers the Jenkins pipeline.

