# Node.js Nyan Cat Application - Cloud-Native Deployment

## Project Overview

This project demonstrates a complete cloud-native deployment of a Node.js Nyan Cat application on AWS EKS (Elastic Kubernetes Service) using modern DevOps practices. The application consists of a three-tier architecture with a MySQL database, Node.js API backend, and a web frontend, all containerized and deployed using Kubernetes. The infrastructure is provisioned using Terraform, with multiple deployment options including GitHub Actions CI/CD, Jenkins pipelines, and GitOps with ArgoCD. The project showcases best practices for container orchestration, infrastructure as code, automated testing, security scanning, and continuous deployment in a production-ready environment.

## Main Project Components

### 1. **Application Services** (`Kubernetes-Helm/`)
The core application is split into three microservices, each packaged as a Helm chart for easy deployment and management. The **MySQL** service provides persistent data storage using StatefulSets with EBS volumes, ensuring data durability across pod restarts. The **API** service is a Node.js backend that connects to MySQL and exposes RESTful endpoints, configured with Horizontal Pod Autoscaling (HPA) to handle variable loads. The **Web** service is a Node.js frontend that communicates with the API service and serves the Nyan Cat interface to users. All services include health checks, resource limits, and are designed to run in the `nodejs` namespace with proper service discovery.

### 2. **Infrastructure as Code** (`Terraform/`)
Terraform modules provision and manage the entire AWS infrastructure required for the application. The **cluster** module creates an EKS cluster with managed node groups, VPC networking, security groups, and IAM roles with OIDC provider for service account authentication. The **backend-bucket** module sets up S3 buckets for storing Terraform state with versioning and encryption enabled. The **github-oidc-policy** module configures GitHub Actions OIDC authentication, allowing workflows to assume IAM roles without storing AWS credentials. Additional modules handle EBS CSI driver setup, storage classes, and Helm deployments, providing a complete infrastructure foundation.

### 3. **CI/CD Pipelines** (`.github/workflows/`)
GitHub Actions workflows automate the entire software delivery lifecycle from code commit to production deployment. The **image build workflows** (`create_api.yaml`, `create_web.yaml`) build Docker images, run comprehensive tests (lint, unit, integration, security), scan for vulnerabilities, and push to AWS ECR with semantic versioning. The **cluster management workflows** (`create_cluster.yaml`, `destroy_cluster.yaml`) provision and tear down EKS infrastructure using Terraform with proper state management. The **application deployment workflows** (`deploy_application.yaml`) deploy the full stack to Kubernetes using Helm, including MySQL with persistent storage, API and Web services with autoscaling, and comprehensive health checks.

### 4. **GitOps with ArgoCD** (`ArgoCD/`)
ArgoCD provides declarative GitOps continuous delivery for Kubernetes applications, automatically syncing cluster state with Git repository definitions. The **application manifests** (`api_app.yaml`, `web_app.yaml`, `mysql_app.yaml`) define each service's deployment configuration, including Helm values, resource limits, and sync policies. The **App of Apps pattern** (`nodejs-app-stack.yaml`) manages all three services as a single unit, enabling coordinated deployments and rollbacks. ArgoCD is configured with IRSA (IAM Roles for Service Accounts) for ECR access, automated sync policies for continuous deployment, and self-healing capabilities to maintain desired state.

### 5. **Jenkins CI/CD** (`Jenkins-Deployment/`)
Jenkins provides an alternative CI/CD platform with a comprehensive pipeline for building, testing, and deploying applications. The **Jenkinsfile** defines a multi-stage pipeline including code checkout, Docker image building with Kaniko (rootless container builds), image scanning, Kubernetes deployment, and automated testing. Jenkins is deployed on EKS using Helm with persistent storage, RBAC configuration for cluster access, and IRSA for ECR authentication. The deployment includes Jenkins agents for distributed builds, integration with GitHub webhooks for automated triggers, and a web UI for pipeline visualization and management.

---

## Prerequisites

### Required Tools

Install the following tools before deploying the application:

#### 1. **AWS CLI** (v2.x or later)
```bash
# Linux/macOS
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# Windows (PowerShell)
msiexec.exe /i https://awscli.amazonaws.com/AWSCLIV2.msi

# Verify installation
aws --version

# Configure AWS credentials
aws configure
```

#### 2. **kubectl** (v1.28 or later)
```bash
# Linux
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
sudo mv kubectl /usr/local/bin/

# macOS
brew install kubectl

# Windows (PowerShell)
choco install kubernetes-cli

# Verify installation
kubectl version --client
```

#### 3. **Terraform** (v1.6.0 or later)
```bash
# Linux
wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
unzip terraform_1.6.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/

# macOS
brew install terraform

# Windows (PowerShell)
choco install terraform

# Verify installation
terraform version
```

#### 4. **Helm** (v3.12 or later)
```bash
# Linux/macOS
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# Windows (PowerShell)
choco install kubernetes-helm

# Verify installation
helm version
```

#### 5. **Docker** (v24.x or later)
```bash
# Linux (Ubuntu/Debian)
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# macOS
# Download Docker Desktop from https://www.docker.com/products/docker-desktop

# Windows
# Download Docker Desktop from https://www.docker.com/products/docker-desktop

# Verify installation
docker --version
```

#### 6. **ArgoCD CLI** (Optional, for GitOps)
```bash
# Linux
curl -sSL -o argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
chmod +x argocd
sudo mv argocd /usr/local/bin/

# macOS
brew install argocd

# Windows (PowerShell)
$url = "https://github.com/argoproj/argo-cd/releases/latest/download/argocd-windows-amd64.exe"
$output = "$env:USERPROFILE\argocd.exe"
Invoke-WebRequest -Uri $url -OutFile $output

# Verify installation
argocd version --client
```

### AWS Account Setup

#### 1. **Create AWS Account**
- Sign up at https://aws.amazon.com/
- Verify email and set up billing

#### 2. **Create IAM User for Terraform**
```bash
# Create IAM user with AdministratorAccess (for initial setup)
aws iam create-user --user-name terraform-user

# Attach admin policy
aws iam attach-user-policy \
  --user-name terraform-user \
  --policy-arn arn:aws:iam::aws:policy/AdministratorAccess

# Create access keys
aws iam create-access-key --user-name terraform-user

# Save the AccessKeyId and SecretAccessKey
```

#### 3. **Configure AWS Credentials**
```bash
# Set up AWS profile
aws configure --profile terraform
# Enter: Access Key ID
# Enter: Secret Access Key
# Enter: Default region (e.g., us-east-1)
# Enter: Default output format (json)

# Verify configuration
aws sts get-caller-identity --profile terraform
```

### GitHub Repository Setup

#### 1. **Fork/Clone Repository**
```bash
# Clone the repository
git clone https://github.com/K8-Team/project-nodejs-app.git
cd project-nodejs-app
```

#### 2. **Configure GitHub Secrets**

Go to **Settings → Secrets and variables → Actions** and add:

| Secret Name | Description | How to Get |
|-------------|-------------|------------|
| `AWS_ACCOUNT_ID` | Your AWS Account ID | `aws sts get-caller-identity --query Account --output text` |
| `AWS_ACCESS_KEY_ID` | AWS Access Key | From IAM user creation |
| `AWS_SECRET_ACCESS_KEY` | AWS Secret Key | From IAM user creation |
| `DOCKERHUB_USERNAME` | Docker Hub username | Your Docker Hub account |
| `DOCKERHUB_TOKEN` | Docker Hub access token | Docker Hub → Account Settings → Security |

#### 3. **Update Repository URLs**

Update the repository URL in ArgoCD manifests:
```bash
# Edit these files and replace with your repository URL:
# - ArgoCD/api_app.yaml
# - ArgoCD/web_app.yaml
# - ArgoCD/mysql_app.yaml
# - ArgoCD/nodejs-app-stack.yaml

# Find and replace
sed -i 's|https://github.com/K8-Team/project-nodejs-app.git|https://github.com/YOUR_USERNAME/project-nodejs-app.git|g' ArgoCD/*.yaml
```








## Access ArgoCD 

```bash
# Port-forward to ArgoCD
kubectl port-forward -n argocd svc/argocd-server 8080:443

# Open browser: https://localhost:8080
# Username: admin
# Get the current admin password hash
kubectl get secret argocd-secret -n argocd -o jsonpath="{.data.admin\.password}" | base64 --decode
echo ""
# Password: (from workflow output)
```







## Access Jenkins

```bash
# Port-forward to Jenkins
kubectl port-forward -n jenkins svc/jenkins 8080:8080

# Open browser: http://localhost:8080
# Username: admin
# Get Jenkins password
kubectl get secret -n jenkins jenkins -o jsonpath="{.data.jenkins-admin-password}" | base64 --decode
echo
# Password: (from above command)

```

### Configure Jenkins Pipeline

1. In Jenkins UI, click **"New Item"**
2. Enter name: `CD`
3. Select **"Pipeline"**
4. Under **Pipeline**, select **"Pipeline script from SCM"**
5. SCM: **Git**
6. Repository URL: `https://github.com/YOUR_USERNAME/project-nodejs-app.git`
7. Script Path: `Jenkins-Deployment/Jenkinsfile`
8. Click **"Save"**






## Deploy Applications with Helm

```bash
# Create namespace
kubectl create namespace nodejs

# Deploy MySQL
helm install mysql ./Kubernetes-Helm/mysql \
  --namespace nodejs \
  --set statefulset.image.tag=8.0

# Deploy API
helm install api ./Kubernetes-Helm/api \
  --namespace nodejs \
  --set deployment.image.repository=$(aws sts get-caller-identity --query Account --output text).dkr.ecr.us-east-1.amazonaws.com/nodejs-nyan-app/api \
  --set deployment.image.tag=latest

# Deploy Web
helm install web ./Kubernetes-Helm/web \
  --namespace nodejs \
  --set deployment.image.repository=$(aws sts get-caller-identity --query Account --output text).dkr.ecr.us-east-1.amazonaws.com/nodejs-nyan-app/web \
  --set deployment.image.tag=latest
```

