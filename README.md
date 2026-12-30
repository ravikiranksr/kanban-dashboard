# Project-02: Deploy a React Application Using Docker and Jenkins on AWS

![AWS](https://img.shields.io/badge/Cloud-AWS-orange)
![Jenkins](https://img.shields.io/badge/CI%2FCD-Jenkins-red)
![Docker](https://img.shields.io/badge/Container-Docker-blue)
![React](https://img.shields.io/badge/Frontend-React-blue)
![Node.js](https://img.shields.io/badge/Node.js-22-green)
![Nginx](https://img.shields.io/badge/Web_Server-Nginx-brightgreen)
![Deployment](https://img.shields.io/badge/Deployment-Verified-success)

## 1. Project Overview

**Project Name:** Deploy Your Code on a Docker Container using Jenkins on AWS

**Objective:** Build an automated CI/CD pipeline using Jenkins, Docker, GitHub, Docker Hub, and AWS EC2 to deploy a React-based Kanban Dashboard application.

This project demonstrates an end-to-end DevOps workflow:

- Source code management using Git and GitHub.
- Automated CI/CD using Jenkins.
- Dependency installation and application validation.
- React production build using Node.js and Vite.
- Multi-stage Docker image creation.
- Docker image publishing to Docker Hub.
- SSH-based remote deployment to AWS EC2.
- Standard container deployment.
- Blue-Green deployment.
- GitHub webhook integration.
- Docker health checks and security scanning.
- Nginx reverse proxy configuration.
- Deployment validation and rollback procedures.

The primary goal is to automate application deployment so that a GitHub push can trigger Jenkins and deploy the application without manual deployment steps.

## 2. Project Architecture

### Architecture Diagram

```mermaid
flowchart TD
    A[Developer] --> B[GitHub Repository]
    B -->|GitHub Webhook| C[Jenkins EC2]

    C --> D[Checkout Source Code]
    D --> E[Install Dependencies]
    E --> F[ESLint Validation]
    F --> G[Vite Production Build]
    G --> H[Docker Image Build]
    H --> I[Docker Hub]

    I --> J[SSH Deployment]
    J --> K[Application EC2]

    K --> L[Docker Containers]
    L --> M[Standard Port 8080]
    L --> N[Blue Port 8081]
    L --> O[Green Port 8082]

    M --> P[Host Nginx Port 80]
    N --> P
    O --> P

    P --> Q[Kanban Dashboard]
    Q --> R[User Browser]
```

### CI/CD Workflow

1. Developer pushes code to GitHub.
2. GitHub webhook triggers the Standard Jenkins pipeline.
3. Jenkins checks out the source code.
4. Jenkins installs dependencies using `npm ci`.
5. Jenkins runs ESLint validation.
6. Jenkins generates the React production build.
7. Jenkins creates a multi-stage Docker image.
8. Jenkins pushes the image to Docker Hub.
9. Jenkins connects to Application EC2 using SSH.
10. Application EC2 downloads the required Docker image.
11. Jenkins deploys the new container.
12. Docker health checks verify application availability.
13. Host Nginx routes production traffic to the active container.
14. Jenkins verifies the deployment result.

## 3. Technology Stack

| Technology | Purpose |
|---|---|
| AWS EC2 | Cloud infrastructure |
| Ubuntu 24.04 LTS | Operating system |
| Git and GitHub | Source code management |
| Jenkins 2.580.3 | CI/CD automation |
| Java 21 | Jenkins runtime |
| Docker Engine | Containerization |
| Docker Hub | Container image registry |
| Node.js 22 | Build environment |
| React 18 | Frontend application |
| TypeScript | Application development |
| Vite | Frontend build tool |
| Nginx | Web server and reverse proxy |
| Trivy | Docker image vulnerability scanning |
| npm audit | Dependency vulnerability checking |
| SSH | Remote deployment |

## 4. AWS Infrastructure

The project uses two Ubuntu EC2 instances in AWS Mumbai Region.

**AWS Region:** `ap-south-1`

| Resource | Jenkins EC2 | Application EC2 |
|---|---|---|
| Operating System | Ubuntu 24.04 | Ubuntu 24.04 |
| Private IP | 10.0.6.175 | 10.0.14.180 |
| Purpose | CI/CD automation | Application hosting |
| Jenkins | Installed | Not required |
| Docker | Installed | Installed |
| Nginx | Not required | Installed |

Public IP addresses can change when EC2 instances are stopped and started. Always check the current public IP in the AWS console.

### EC2 Instance 1: Jenkins Server

**Private IP:** `10.0.6.175`

**Purpose:** CI/CD automation server.

Installed components:

- Jenkins 2.580.3
- Java 21
- Docker Engine 29.10.2
- Git
- Jenkins Pipeline plugins

Jenkins is responsible for:

- Source code checkout.
- Application build and validation.
- Docker image creation.
- Docker Hub publishing.
- Remote deployment.
- Deployment health verification.

Jenkins URL:

```text
http://<JENKINS_PUBLIC_IP>:8080
```

### EC2 Instance 2: Application Server

**Private IP:** `10.0.14.180`

**Purpose:** Run the containerized Kanban Dashboard application.

Installed components:

- Ubuntu 24.04 LTS
- Docker Engine
- Nginx
- Git
- Trivy

Project directory:

```bash
/home/ubuntu/kanban-dashboard
```

Production application URL:

```text
http://<APPLICATION_PUBLIC_IP>/
```

## 5. GitHub Repository

**Repository:**

https://github.com/ravikiranksr/kanban-dashboard

**Docker Hub:**

https://hub.docker.com/r/ravikiranksr/kanban-dashboard

### Important Project Files

```text
kanban-dashboard/
│
├── Evidence/
│   ├── #1_Bluegreen_Pipeline_Console_Output.txt
│   ├── #2_Bluegreen_Pipeline_Console_Output.txt
│   ├── #2_Standard_Pipeline_Console_Output.txt
│   └── Evidence_Deploy a React Application Using Docker and Jenkins on AWS.pptx
├── deploy/
│   ├── nginx-bluegreen.conf
│   └── nginx-standard.conf
├── public/
├── scripts/
├── src/
├── .dockerignore
├── .gitignore
├── Dockerfile
├── Jenkinsfile.bluegreen
├── Jenkinsfile.standard
├── README.md
├── eslint.config.js
├── index.html
├── nginx.conf
├── package-lock.json
├── package.json
├── postcss.config.js
├── tailwind.config.js
├── tsconfig.app.json
├── tsconfig.json
├── tsconfig.node.json
├── vite.config.ts
└── ...
```

### Pipeline Files

| File | Purpose |
|---|---|
| Jenkinsfile | Standard deployment pipeline |
| Jenkinsfile.bluegreen | Blue-Green deployment pipeline |
| Dockerfile | Multi-stage Docker build |
| nginx.conf | Nginx configuration inside Docker |
| deploy/nginx-standard.conf | Standard host Nginx configuration |
| deploy/nginx-bluegreen.conf | Blue-Green host Nginx configuration |

## 6. Application Setup

Clone the repository:

```bash
git clone https://github.com/ravikiranksr/kanban-dashboard.git

cd kanban-dashboard
```

Install dependencies:

```bash
npm ci
```

Run code quality validation:

```bash
npm run lint
```

Build the React application:

```bash
npm run build
```

Production build output:

```text
dist/
```

Run the development server for testing:

```bash
npm run dev -- --host 0.0.0.0
```

Default Vite development port:

```text
5173
```

The production application is served through Docker and Nginx, not the Vite development server.

## 7. Docker Containerization

The application uses a multi-stage Docker build.

### Build Stage

- Uses Node.js 22 Alpine.
- Installs dependencies using `npm ci`.
- Copies application source code.
- Runs the production build.
- Generates optimized static files in `dist/`.

### Runtime Stage

- Uses unprivileged Nginx Alpine.
- Updates Alpine runtime packages during image build.
- Copies only production build artifacts.
- Runs as non-root user UID/GID 101.
- Exposes container port 8080.
- Includes Docker health checks.

### Dockerfile

```dockerfile
# ==========================================
# Stage 1: Build React application
# ==========================================
FROM node:22-alpine AS build

WORKDIR /app

# Install dependencies
COPY package*.json ./
RUN npm ci

# Copy application source
COPY . .

# Build production application
RUN npm run build

# ==========================================
# Stage 2: Production runtime
# ==========================================
FROM nginxinc/nginx-unprivileged:alpine

USER root
RUN apk upgrade --no-cache

USER 101:101

# Copy production build files
COPY --from=build --chown=101:101 /app/dist/ /usr/share/nginx/html/

# Copy Nginx configuration
COPY --chown=101:101 nginx.conf /etc/nginx/conf.d/default.conf

# Run as non-root user
USER 101:101

# Application port
EXPOSE 8080

# Container health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1
```

### Docker Ignore

The `.dockerignore` file excludes unnecessary files from the Docker build context.

```text
node_modules
dist
.git
.gitignore
.env
.env.*
!.env.example
*.pem
*.key
*.log
npm-debug.log*
Dockerfile*
docker-compose*
README.md
Evidence
```

### Manual Docker Build

```bash
docker build -t kanban-dashboard:v1 .
```

### Manual Docker Run

```bash
docker run -d \
  --name kanban-app \
  -p 8080:8080 \
  kanban-dashboard:v1
```

Test the container:

```bash
curl -I http://localhost:8080
```

Check health:

```bash
docker ps
```

```bash
docker inspect --format='{{.State.Health.Status}}' kanban-app
```

## 8. Docker Hub Configuration

**Docker Hub repository:**

```text
ravikiranksr/kanban-dashboard
```

The Jenkins pipelines build and publish unique image tags.

### Standard Pipeline Image Example

```text
ravikiranksr/kanban-dashboard:jenkins-kanban-dashboard-standard_pipeline-2
```

### Blue-Green Pipeline Image Example

```text
ravikiranksr/kanban-dashboard:jenkins-kanban-dashboard-bluegreen-1
```

```text
ravikiranksr/kanban-dashboard:jenkins-kanban-dashboard-bluegreen-2
```

The pipelines also update the `latest` tag.

Unique build tags provide deployment traceability and make it easier to identify the exact application version deployed.

The deployment process uses unique tags rather than relying on `latest`.

## 9. Jenkins Installation and Configuration

Jenkins is installed on the Jenkins EC2 instance.

Check Java:

```bash
java -version
```

Check Jenkins:

```bash
sudo systemctl status jenkins
```

Check Docker:

```bash
docker --version
```

Check Jenkins Docker access:

```bash
sudo -u jenkins docker version
```

### Jenkins Plugins

The project uses:

- Pipeline
- Git
- GitHub
- Docker Pipeline
- Credentials Binding

### Jenkins Credentials

The following credentials are stored securely in Jenkins Credentials Manager.

| Credential ID | Purpose |
|---|---|
| dockerhub-creds | Docker Hub authentication |
| app-server-ssh | SSH access to Application EC2 |

The SSH credential uses an SSH username and private key.

The Docker Hub credential uses a username and access token.

**Security rule:** Never store passwords, access tokens, or private keys in GitHub or directly inside Jenkinsfiles.

### Jenkins Standard Pipeline Job

Job name:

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
| Script Path | Jenkinsfile.standard |
| Lightweight Checkout | Enabled |
| GitHub Hook Trigger | Enabled |

### Jenkins Blue-Green Pipeline Job

Job name:

```text
kanban-dashboard-bluegreen
```

Configuration:

| Setting | Value |
|---|---|
| Job Type | Pipeline |
| Definition | Pipeline script from SCM |
| SCM | Git |
| Repository | https://github.com/ravikiranksr/kanban-dashboard.git |
| Branch | */main |
| Script Path | Jenkinsfile.bluegreen |
| Lightweight Checkout | Enabled |
| GitHub Hook Trigger | Disabled |

The Blue-Green job is executed manually.

## 10. Standard Deployment Strategy

The Standard pipeline is maintained in:

```text
Jenkinsfile.standard
```

### Standard Deployment Architecture

```text
GitHub
   |
   v
Jenkins Standard Pipeline
   |
   v
Checkout and Build
   |
   v
Docker Image Creation
   |
   v
Push to Docker Hub
   |
   v
SSH to Application EC2
   |
   v
Candidate Container
   |
   v
Candidate Health Check
   |
   v
Production Container
   |
   v
Nginx Validation
   |
   v
HTTP Verification
```

### Production Container

Container name:

```text
kanban-container
```

Production container port:

```text
8080
```

Host binding:

```text
127.0.0.1:8080 -> container:8080
```

### Standard Deployment Process

1. Jenkins checks out the latest GitHub source code.
2. Jenkins installs dependencies.
3. Jenkins runs lint and production build.
4. Jenkins builds a uniquely tagged Docker image.
5. Jenkins pushes the image to Docker Hub.
6. Jenkins connects to Application EC2.
7. The new candidate container starts on a temporary local port.
8. Candidate health is checked.
9. The production container is replaced.
10. Host Nginx configuration is installed and validated.
11. Nginx is reloaded.
12. Application HTTP response is verified.

### Rollback

The Standard pipeline preserves the previous production container during deployment.

If deployment validation or Nginx configuration fails, the pipeline attempts to restore the previous container and Nginx configuration.

This reduces the risk of application downtime caused by an unsuccessful deployment.

## 11. Blue-Green Deployment Strategy

The Blue-Green pipeline is maintained in:

```text
Jenkinsfile.bluegreen
```

This strategy maintains two application deployment slots.

### Blue-Green Container Configuration

| Slot | Container Name | Host Port | Container Port |
|---|---|---:|---:|
| Blue | kanban-blue | 8081 | 8080 |
| Green | kanban-green | 8082 | 8080 |

### Blue-Green Architecture

```text
                 User Traffic
                      |
                      v
                Host Nginx :80
                      |
                      v
               Active Upstream
                      |
              +-------+-------+
              |               |
              v               v
          Blue Slot       Green Slot
          Port 8081       Port 8082
              |               |
              v               v
          Docker           Docker
          Container        Container
```

Only the active slot receives production traffic through Nginx.

### Deployment Flow

1. Jenkins builds and publishes a uniquely tagged image.
2. Jenkins connects to Application EC2.
3. Jenkins detects the currently active slot.
4. Jenkins selects the inactive slot.
5. The new image is deployed to the inactive slot.
6. The new container is health-checked.
7. Nginx upstream is changed to the new slot.
8. Nginx configuration is tested.
9. Nginx is reloaded.
10. Application HTTP response is verified.
11. The previous slot remains available for recovery.

### Slot Switching Logic

| Current Active Slot | Next Deployment Slot |
|---|---|
| Standard - 8080 | Blue - 8081 |
| Blue - 8081 | Green - 8082 |
| Green - 8082 | Blue - 8081 |

### Benefits

- Reduces deployment downtime.
- Allows testing before switching production traffic.
- Keeps the previous slot available.
- Simplifies application version switching.
- Supports safer deployment and recovery.

**Important:** Standard and Blue-Green pipelines share the same host Nginx production configuration. Do not execute both deployment jobs simultaneously. Concurrent deployments could interfere with traffic switching.

## 12. Nginx Configuration

Host Nginx is used as a reverse proxy on Application EC2.

Configuration file:

```text
/etc/nginx/sites-available/kanban-app
```

Enabled configuration:

```text
/etc/nginx/sites-enabled/kanban-app
```

Host Nginx listens on:

```text
Port 80
```

It forwards requests to the currently active application container.

### Example Standard Upstream

```nginx
upstream kanban_backend {
    server 127.0.0.1:8080;
}
```

### Example Blue Upstream

```nginx
upstream kanban_backend {
    server 127.0.0.1:8081;
}
```

### Example Green Upstream

```nginx
upstream kanban_backend {
    server 127.0.0.1:8082;
}
```

The actual upstream is managed by the deployment pipelines.

### Nginx Validation

```bash
sudo nginx -t
```

Reload:

```bash
sudo systemctl reload nginx
```

Check configuration:

```bash
cat /etc/nginx/sites-available/kanban-app
```

Check enabled sites:

```bash
ls -l /etc/nginx/sites-enabled/
```

## 13. GitHub Webhook Integration

The Standard Jenkins pipeline is configured for automatic execution when code is pushed to the `main` branch.

### Webhook Endpoint

```text
http://<JENKINS_PUBLIC_IP>:8080/github-webhook/
```

### GitHub Configuration

1. Open the GitHub repository.
2. Go to Settings.
3. Open Webhooks.
4. Add or verify the Jenkins webhook URL.
5. Select the push event.
6. Save the webhook.
7. Push a new commit to the `main` branch.
8. Verify the automatically triggered Jenkins build.

### Jenkins Trigger Configuration

| Jenkins Job | GitHub Webhook |
|---|---|
| kanban-dashboard-standard_pipeline | Enabled |
| kanban-dashboard-bluegreen | Disabled |

Only the Standard pipeline automatically triggers from the configured webhook.

The Blue-Green pipeline is manually triggered.

### Verified Webhook Test

A README-only commit was pushed to GitHub:

```text
Commit: 7d1627e496dc53024abac2e574d4e347724b8cd7
```

This automatically triggered:

```text
Jenkins Job: kanban-dashboard-pipeline
Build: #2
Result: SUCCESS
```

No manual Build Now action was required.

This verifies the GitHub-to-Jenkins webhook integration.

## 14. Deployment Verification and Evidence

The following deployments were successfully verified.

| Deployment | Jenkins Job | Build | Result |
|---|---|---:|---|
| Automatic Webhook Deployment | kanban-dashboard-stanard_pipeline | #2 | SUCCESS |
| Blue-Green Deployment | kanban-dashboard-bluegreen | #1 | SUCCESS |
| Blue-Green Deployment | kanban-dashboard-bluegreen | #2 | SUCCESS |


### GitHub Webhook Deployment: Build #2

Image:

```text
ravikiranksr/kanban-dashboard:jenkins-kanban-dashboard-standard_pipeline-2
```

Verified production state after Build #2:

| Container | Image Tag | Status | Host Port |
|---|---|---|---:|
| kanban-container | jenkins-kanban-dashboard-standard_pipeline-2 | healthy | 8080 |
| kanban-blue | jenkins-kanban-dashboard-bluegreen-1 | healthy | 8081 |
| kanban-green | jenkins-kanban-dashboard-bluegreen-2 | healthy | 8082 |

Active Nginx upstream:

```text
127.0.0.1:8080
```

### Blue-Green Deployment: Build #1

Image:

```text
ravikiranksr/kanban-dashboard:jenkins-kanban-dashboard-bluegreen-1
```

Verified pipeline output:

```text
BLUE-GREEN DEPLOYMENT SUCCESSFUL

Previous active slot: Standard
New active slot: Blue
Active port: 8081
Application health: OK

Finished: SUCCESS
```

### Blue-Green Deployment: Build #2

Image:

```text
ravikiranksr/kanban-dashboard:jenkins-kanban-dashboard-bluegreen-2
```

Verified pipeline output:

```text
BLUE-GREEN DEPLOYMENT SUCCESSFUL

Previous active slot: Blue
New active slot: Green
Active port: 8082
Application health: OK

Finished: SUCCESS
```

### Application Verification Commands

```bash
docker ps
```

```bash
sudo nginx -t
```

```bash
curl -I http://localhost/
```

```bash
curl -I http://<APPLICATION_PUBLIC_IP>/
```

Verified results:

```text
Local HTTP response: 200
Public HTTP response: 200
Nginx configuration test: successful
Production container health: healthy
```

## 15. AWS Security Group Configuration

### 15.1 Actual Configuration Used in This Project

During project implementation, the same security group was attached to both Jenkins EC2 and Application EC2.

Security Group ID:

```text
sg-0d8f79813135578fa
```

Actual inbound rules after cleanup:

| Type | Protocol | Port | Source | Purpose |
|---|---|---:|---|---|
| SSH | TCP | 22 | Same security group | Jenkins-to-Application SSH |
| SSH | TCP | 22 | 13.233.177.0/29 | EC2 Instance Connect |
| HTTP | TCP | 80 | 0.0.0.0/0 | Public application access |

Public inbound TCP 8080 was removed.

The same security group was used on both instances for the implementation and testing phase.

This is the actual configuration and should not be confused with the recommended architecture below.

### 15.2 Recommended DevOps Method: Separate Security Groups (below SG's migrated safely) 

For a better production architecture, create two separate security groups.

#### A. Jenkins-SG

Attach Jenkins-SG only to Jenkins EC2.

Recommended inbound rules:

| Type | Protocol | Port | Source | Purpose |
|---|---|---:|---|---|
| SSH | TCP | 22 | Administrator public IP `/32` | SSH administration |
| Custom TCP | TCP | 8080 | Administrator public IP `/32` | Jenkins web interface |

Recommended outbound access:

| Protocol | Port | Destination / Purpose |
|---|---:|---|
| TCP | 443 | GitHub and Docker Hub HTTPS |
| TCP | 22 | Application EC2 SSH deployment |

Do not expose Jenkins port 8080 to `0.0.0.0/0`.

#### B. Application-SG

Attach Application-SG only to Application EC2.

Recommended inbound rules for the current direct-public-access architecture:

| Type | Protocol | Port | Source | Purpose |
|---|---|---:|---|---|
| HTTP | TCP | 80 | 0.0.0.0/0 | Public application access |
| SSH | TCP | 22 | Jenkins-SG | Jenkins deployment |
| SSH | TCP | 22 | Administrator public IP `/32` | Optional administrator access |

Recommended outbound access:

- HTTPS TCP 443 for Docker Hub image pulls.
- Required package repository and operating-system updates.
- Other necessary destinations only.

Application container ports 8080, 8081 and 8082 should remain bound to localhost:

```text
127.0.0.1
```

They should not be exposed publicly.

### 15.3 Recommended Production Architecture with an ALB

A more production-oriented architecture should use an Application Load Balancer.

```text
                 Internet
                     |
                     v
                 ALB-SG
                     |
                     | Application traffic
                     v
              Application-SG
                     |
                     v
              Host Nginx / App

               Jenkins-SG
                     |
                     | SSH deployment
                     v
              Application-SG
```

Recommended rules:

**ALB-SG**

- HTTP TCP 80 from the internet.
- HTTPS TCP 443 from the internet.

**Application-SG**

- Application traffic only from ALB-SG.
- SSH TCP 22 from Jenkins-SG.
- No public access to application container ports.

**Jenkins-SG**

- Jenkins UI TCP 8080 from administrator IP `/32`.
- SSH TCP 22 from approved administrator access only.
- Outbound access to required services.

Configure HTTPS using an appropriate TLS certificate.

### 15.4 Safe Security Group Migration

Do not remove the existing shared security group until the new groups are created and tested.

Recommended sequence:

1. Create Jenkins-SG.
2. Create Application-SG.
3. Attach Jenkins-SG to Jenkins EC2.
4. Attach Application-SG to Application EC2.
5. Verify administrator access to Jenkins.
6. Verify Jenkins SSH access to Application EC2.
7. Verify public application access.
8. Run a Jenkins deployment successfully.
9. Remove the old shared security group only after all tests pass.

This avoids accidental loss of SSH and Jenkins access.

## 16. Security Hardening and Vulnerability Scanning

### 16.1 Trivy Installation

Trivy was installed on Application EC2.

Check version:

```bash
trivy --version
```

### 16.2 Docker Image Vulnerability Scan

A Trivy scan was performed against the production image.

```bash
trivy image \
  --scanners vuln,secret,misconfig \
  --severity HIGH,CRITICAL \
  --format table \
  ravikiranksr/kanban-dashboard:1
```

Save the report:

```bash
mkdir -p ~/kanban-dashboard/Evidence/security

trivy image \
  --scanners vuln,secret,misconfig \
  --severity HIGH,CRITICAL \
  --format table \
  --output ~/kanban-dashboard/Evidence/security/trivy-kanban-1.txt \
  ravikiranksr/kanban-dashboard:1
```

Verified result:

```text
Target: ravikiranksr/kanban-dashboard:1
OS: Alpine 3.24.2
HIGH and CRITICAL OS vulnerability findings: 0
Secrets: -
Misconfigurations: -
```

This result applies to the reported OS image scan. It does not prove that every application or dependency vulnerability is absent.

### 16.3 npm Production Dependency Audit

Run:

```bash
npm audit --omit=dev
```

Verified result:

```text
found 0 vulnerabilities
```

The full development dependency audit previously reported vulnerabilities, including HIGH and CRITICAL findings.

Therefore, the production-only audit result should not be described as a clean audit of all development dependencies.

### 16.4 Docker Non-Root Verification

The runtime container uses UID/GID `101:101`.

Verify:

```bash
docker inspect \
  --format='User={{.Config.User}}' \
  kanban-container
```

Verify health:

```bash
docker inspect \
  --format='Health={{.State.Health.Status}}' \
  kanban-container
```

### 16.5 Security Best Practices

- Use multi-stage Docker builds.
- Run containers as non-root.
- Update base images regularly.
- Scan images before deployment.
- Avoid storing credentials in source code.
- Use Jenkins Credentials Manager.
- Restrict Jenkins UI access.
- Restrict SSH access.
- Keep application container ports private.
- Review dependency vulnerabilities regularly.
- Use HTTPS for production applications.

## 17. Useful Linux, Docker and Nginx Commands

### Docker Commands

List running containers:

```bash
docker ps
```

List all containers:

```bash
docker ps -a
```

List Docker images:

```bash
docker images
```

View container logs:

```bash
docker logs kanban-container
```

Follow live logs:

```bash
docker logs -f kanban-container
```

Inspect a container:

```bash
docker inspect kanban-container
```

Check resource usage:

```bash
docker stats
```

Check Docker service:

```bash
sudo systemctl status docker
```

### Nginx Commands

```bash
sudo nginx -t
```

```bash
sudo systemctl status nginx
```

```bash
sudo systemctl reload nginx
```

```bash
sudo tail -f /var/log/nginx/access.log
```

```bash
sudo tail -f /var/log/nginx/error.log
```

### Network Commands

Check listening ports:

```bash
sudo ss -lntp
```

Check application ports:

```bash
sudo ss -lntp | grep -E ':8080|:8081|:8082'
```

Test local application:

```bash
curl -I http://localhost/
```

Test public application:

```bash
curl -I http://<APPLICATION_PUBLIC_IP>/
```

### Jenkins Commands

```bash
sudo systemctl status jenkins
```

```bash
sudo systemctl restart jenkins
```

```bash
sudo journalctl -u jenkins -f
```

## 18. Troubleshooting Guide

| Issue | Possible Cause | Recommended Check |
|---|---|---|
| Jenkins cannot access GitHub | Network or SCM configuration | Jenkins checkout logs |
| npm build fails | Dependency or TypeScript error | npm build output |
| Docker build fails | Dockerfile or build context | Docker build logs |
| Docker Hub push fails | Authentication issue | Jenkins credentials |
| SSH deployment fails | Security group or SSH key issue | SSH connection and Jenkins logs |
| Container unhealthy | Application or Nginx issue | Docker logs and health status |
| HTTP 502 | Incorrect Nginx upstream | Active upstream and container status |
| Webhook does not trigger | Incorrect webhook or job trigger | GitHub webhook delivery |
| Nginx configuration fails | Invalid configuration | `sudo nginx -t` |
| Application inaccessible | Security group, Nginx or public IP | Port 80 and EC2 public IP |

### Troubleshooting Sequence on Application EC2

```bash
docker ps -a
```

```bash
docker logs kanban-container --tail 100
```

```bash
sudo nginx -t
```

```bash
sudo systemctl status nginx
```

```bash
curl -I http://localhost/
```

For Jenkins-related failures, inspect the relevant Jenkins build console output.

## 19. Operational Best Practices

1. Make code changes and test them before pushing.
2. Commit and push changes to GitHub.
3. Allow the configured webhook to trigger the Standard pipeline.
4. Monitor Jenkins build results.
5. Verify production application availability.
6. Use Blue-Green deployment when required.
7. Never execute Standard and Blue-Green deployments concurrently.
8. Use unique Docker image tags.
9. Keep the previous deployment available until the new version is verified.
10. Store secrets securely.
11. Restrict security group access.
12. Maintain Docker and Nginx health checks.
13. Regularly review security scan results.
14. Keep README and deployment evidence updated.

## 20. Project Evidence Checklist

### AWS Infrastructure

- [ ] Jenkins EC2 instance details.
- [ ] Application EC2 instance details.
- [ ] Actual shared security group configuration.
- [ ] Recommended separate security group design documented.

### GitHub

- [ ] Repository structure.
- [ ] Git commit history.
- [ ] GitHub webhook configuration.
- [ ] Successful webhook delivery.

### Jenkins

- [ ] Standard pipeline configuration.
- [ ] Blue-Green pipeline configuration.
- [ ] Standard Build #10 success.
- [ ] Blue-Green Build #1 success.
- [ ] Webhook-triggered Standard Build #11 success.
- [ ] Jenkins console output.

### Docker and Application

- [ ] Docker Hub image repository.
- [ ] Unique image tags.
- [ ] Running Docker containers.
- [ ] Container health status.
- [ ] Nginx configuration test.
- [ ] Local HTTP 200 response.
- [ ] Public HTTP 200 response.
- [ ] Application visible in browser.

### Security

- [ ] Trivy image scan report.
- [ ] npm production audit report.
- [ ] Docker non-root verification.
- [ ] Container health verification.

## 21. Final Project Outcome

This project successfully demonstrates an end-to-end Docker-based CI/CD pipeline using GitHub, Jenkins, Docker Hub and AWS EC2.

### Verified Achievements

- React application builds successfully.
- ESLint validation passes.
- Multi-stage Docker image builds successfully.
- Docker image is pushed to Docker Hub.
- Jenkins deploys the application through SSH.
- Standard deployment succeeds.
- Blue-Green deployment succeeds.
- GitHub webhook automatically triggers Standard Build #11.
- Docker containers report healthy status.
- Nginx configuration test succeeds.
- Local and public HTTP requests return 200.
- Production dependency audit reports zero vulnerabilities.
- Tested Trivy image scan reports zero HIGH and CRITICAL OS findings.

### Final Deployment Architecture

```text
GitHub
   |
   v
Jenkins CI/CD
   |
   v
Docker Build
   |
   v
Docker Hub
   |
   v
AWS Application EC2
   |
   v
Docker Containers
   |
   v
Host Nginx
   |
   v
Kanban Dashboard
```

**Application:** Kanban Dashboard

**GitHub Repository:**  
https://github.com/ravikiranksr/kanban-dashboard

**Docker Hub Repository:**  
https://hub.docker.com/r/ravikiranksr/kanban-dashboard

**Cloud Platform:** AWS EC2

**CI/CD Tool:** Jenkins

**Containerization:** Docker

**Web Server:** Nginx

**Final Status:** Standard deployment, Blue-Green deployment and automatic GitHub webhook deployment successfully verified.

## 22. Future Improvements

Potential improvements for a production-grade DevOps architecture:

- Configure separate Jenkins and Application security groups.
- Introduce an Application Load Balancer.
- Configure HTTPS using AWS Certificate Manager.
- Add automated image vulnerability scanning to Jenkins.
- Add SonarQube for static code analysis.
- Add automated integration and end-to-end tests.
- Add CloudWatch monitoring and alarms.
- Use AWS Systems Manager for deployment access where appropriate.
- Consider Amazon ECR for private image storage.
- Add deployment notifications.
- Improve automated rollback and release management.
- Implement staging and production environments.

---

**Author:** Project implementation by the repository owner.

**GitHub:** https://github.com/ravikiranksr
*This project was implemented as a hands-on DevOps exercise to demonstrate CI/CD automation, Docker containerization, Jenkins pipelines, deployment strategies, security practices, and application hosting on AWS EC2.*
