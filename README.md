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
├── src/
├── public/
│
├── Dockerfile
├── .dockerignore
├── nginx.conf
│
├── Jenkinsfile
├── Jenkinsfile.bluegreen
│
├── deploy/
│   ├── nginx-standard.conf
│   └── nginx-bluegreen.conf
│
├── evidence/
│   └── security/
│
├── package.json
├── package-lock.json
├── index.html
├── vite.config.ts
├── tsconfig.json
├── eslint.config.js
├── README.md
│
└── ...
```

### Pipeline Files

| File | Purpose |
|---|---|
| Jenkinsfile | Standard deployment pipeline |
| Jenkinsfile.bluegreen | Blue-Green deployment pipeline |
| Dockerfile | Multi-stage Docker build |
| nginx.conf | Nginx configuration inside Docker |
| deploy
