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

---

## Deployment Methods

### Method 1: GitHub Actions (Recommended)

#### Step 1: Create EKS Cluster

1. Go to **Actions** tab in GitHub
2. Select **"Create EKS Cluster with Terraform"**
3. Click **"Run workflow"**
4. Configure:
   - **Action**: `Create_Cluster`
   - **Region**: `us-east-1` (or your preferred region)
   - **Cluster Name**: `my-eks-cluster`
   - **Node Instance Type**: `t3.medium`
   - **Desired Nodes**: `2`
5. Click **"Run workflow"**
6. Wait ~15-20 minutes for cluster creation

#### Step 2: Build and Push Docker Images

**Build API Image:**
1. Go to **Actions** → **"Build/Push Image to AWS ECR"**
2. Click **"Run workflow"**
3. Configure:
   - **Version Bump**: `patch`
   - **Push on Test Failure**: `no`
   - **Image Name**: `api`
   - **ECR Region**: `us-east-1`
   - **ECR Repository**: `nodejs-nyan-app`
4. Click **"Run workflow"**

**Build Web Image:**
1. Repeat above steps with **Image Name**: `web`

#### Step 3: Deploy Applications

1. Go to **Actions** → **"Deploy NodeJS Nyancat with Helm"**
2. Click **"Run workflow"**
3. Configure:
   - **Action**: `Deploy_Application`
   - **Region**: `us-east-1`
   - **Cluster Name**: `my-eks-cluster`
   - **S3 Bucket**: `your-unique-bucket-name`
   - **API Image Tag**: `latest`
   - **Web Image Tag**: `latest`
   - **MySQL Image Tag**: `8.0`
4. Click **"Run workflow"**
5. Wait ~10-15 minutes for deployment

#### Step 4: Access Applications

```bash
# Configure kubectl
aws eks update-kubeconfig --region us-east-1 --name my-eks-cluster

# Check pods
kubectl get pods -n nodejs

# Port-forward to Web service
kubectl port-forward -n nodejs svc/web-service 8080:80

# Open browser: http://localhost:8080
```

### Method 2: GitOps with ArgoCD

#### Step 1: Deploy ArgoCD

1. Go to **Actions** → **"Deploy ArgoCD with Helm"**
2. Click **"Run workflow"**
3. Configure:
   - **Action**: `Deploy_ArgoCD`
   - **Region**: `us-east-1`
   - **Cluster Name**: `my-eks-cluster`
   - **Admin Password**: (leave empty for auto-generated)
4. Click **"Run workflow"**
5. Note the admin password from workflow output

#### Step 2: Access ArgoCD UI

```bash
# Port-forward to ArgoCD
kubectl port-forward -n argocd svc/argocd-server 8080:443

# Open browser: https://localhost:8080
# Username: admin
# Password: (from workflow output)
```

#### Step 3: Update ECR URLs

```bash
# Get your AWS account ID
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

# Update ArgoCD manifests
./ArgoCD/update-ecr-urls.sh $ACCOUNT_ID us-east-1

# Commit and push changes
git add ArgoCD/
git commit -m "Update ECR URLs"
git push
```

#### Step 4: Deploy Applications via ArgoCD

```bash
# Deploy using App of Apps pattern
kubectl apply -f ArgoCD/nodejs-app-stack.yaml

# Or deploy individually
kubectl apply -f ArgoCD/mysql_app.yaml
kubectl apply -f ArgoCD/api_app.yaml
kubectl apply -f ArgoCD/web_app.yaml

# Monitor deployment in ArgoCD UI
```

### Method 3: Jenkins CI/CD

#### Step 1: Deploy Jenkins

1. Go to **Actions** → **"Deploy Jenkins with Helm on ECR"**
2. Click **"Run workflow"**
3. Configure:
   - **Action**: `Deploy_Jenkins`
   - **Region**: `us-east-1`
   - **Cluster Name**: `my-eks-cluster`
   - **Storage Size**: `5Gi`
4. Click **"Run workflow"**

#### Step 2: Access Jenkins

```bash
# Get Jenkins password
kubectl get secret -n jenkins jenkins -o jsonpath="{.data.jenkins-admin-password}" | base64 --decode
echo

# Port-forward to Jenkins
kubectl port-forward -n jenkins svc/jenkins 8080:8080

# Open browser: http://localhost:8080
# Username: admin
# Password: (from above command)
```

#### Step 3: Configure Jenkins Pipeline

1. In Jenkins UI, click **"New Item"**
2. Enter name: `nodejs-nyan-app`
3. Select **"Pipeline"**
4. Under **Pipeline**, select **"Pipeline script from SCM"**
5. SCM: **Git**
6. Repository URL: `https://github.com/YOUR_USERNAME/project-nodejs-app.git`
7. Script Path: `Jenkins-Deployment/Jenkinsfile`
8. Click **"Save"**

#### Step 4: Run Pipeline

1. Click **"Build Now"**
2. Monitor pipeline execution
3. View logs for each stage

### Method 4: Manual Deployment with Terraform and Helm

#### Step 1: Create S3 Backend Bucket

```bash
cd Terraform/backend-bucket

# Initialize Terraform
terraform init

# Create bucket
terraform apply -auto-approve

# Note the bucket name from output
```

#### Step 2: Deploy EKS Cluster

```bash
cd ../cluster

# Initialize with backend
terraform init \
  -backend-config="bucket=YOUR_BUCKET_NAME" \
  -backend-config="key=eks-cluster/terraform.tfstate" \
  -backend-config="region=us-east-1"

# Review plan
terraform plan

# Apply configuration
terraform apply -auto-approve

# Configure kubectl
aws eks update-kubeconfig --region us-east-1 --name my-eks-cluster
```

#### Step 3: Build and Push Docker Images

```bash
# Login to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin $(aws sts get-caller-identity --query Account --output text).dkr.ecr.us-east-1.amazonaws.com

# Build API image
docker build -t api:latest .
docker tag api:latest $(aws sts get-caller-identity --query Account --output text).dkr.ecr.us-east-1.amazonaws.com/nodejs-nyan-app/api:latest
docker push $(aws sts get-caller-identity --query Account --output text).dkr.ecr.us-east-1.amazonaws.com/nodejs-nyan-app/api:latest

# Build Web image
docker build -t web:latest ./web
docker tag web:latest $(aws sts get-caller-identity --query Account --output text).dkr.ecr.us-east-1.amazonaws.com/nodejs-nyan-app/web:latest
docker push $(aws sts get-caller-identity --query Account --output text).dkr.ecr.us-east-1.amazonaws.com/nodejs-nyan-app/web:latest
```

#### Step 4: Deploy Applications with Helm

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

---

## Verification and Testing

### Check Cluster Status

```bash
# View all resources
kubectl get all -n nodejs

# Check pods
kubectl get pods -n nodejs -o wide

# Check services
kubectl get svc -n nodejs

# Check HPA
kubectl get hpa -n nodejs

# Check PVC (for MySQL)
kubectl get pvc -n nodejs
```

### Test Application Health

```bash
# Test API health endpoint
kubectl port-forward -n nodejs svc/api-service 3000:80
curl http://localhost:3000/health

# Test Web application
kubectl port-forward -n nodejs svc/web-service 8080:80
# Open browser: http://localhost:8080
```

### View Logs

```bash
# API logs
kubectl logs -n nodejs -l app=api --tail=50

# Web logs
kubectl logs -n nodejs -l app=web --tail=50

# MySQL logs
kubectl logs -n nodejs -l app=mysql --tail=50
```

### Monitor Resources

```bash
# Node resources
kubectl top nodes

# Pod resources
kubectl top pods -n nodejs

# Describe pod for details
kubectl describe pod -n nodejs <pod-name>
```

---

## Troubleshooting

### Common Issues

#### 1. **Pods Not Starting**

```bash
# Check pod status
kubectl get pods -n nodejs

# Describe pod for events
kubectl describe pod -n nodejs <pod-name>

# Check logs
kubectl logs -n nodejs <pod-name>

# Common causes:
# - Image pull errors (check ECR permissions)
# - Resource limits (check node capacity)
# - Configuration errors (check ConfigMaps/Secrets)
```

#### 2. **Image Pull Errors**

```bash
# Verify ECR repository exists
aws ecr describe-repositories --region us-east-1

# Check IRSA configuration
kubectl describe sa -n nodejs

# Verify IAM role has ECR permissions
aws iam get-role --role-name Role-ArgoCD-Deployment
```

#### 3. **MySQL PVC Pending**

```bash
# Check EBS CSI driver
kubectl get pods -n kube-system -l app.kubernetes.io/name=aws-ebs-csi-driver

# Check storage class
kubectl get storageclass

# Describe PVC for events
kubectl describe pvc -n nodejs
```

#### 4. **Service Not Accessible**

```bash
# Check service endpoints
kubectl get endpoints -n nodejs

# Verify pod labels match service selector
kubectl get pods -n nodejs --show-labels

# Test service connectivity
kubectl run test-pod --rm -it --image=busybox -- wget -O- http://api-service.nodejs.svc.cluster.local
```

---

## Cleanup

### Delete Applications

```bash
# Using Helm
helm uninstall mysql api web -n nodejs

# Using ArgoCD
kubectl delete -f ArgoCD/nodejs-app-stack.yaml

# Delete namespace
kubectl delete namespace nodejs
```

### Destroy EKS Cluster

**Via GitHub Actions:**
1. Go to **Actions** → **"Destroy EKS Cluster"**
2. Click **"Run workflow"**
3. Configure cluster name and region
4. Click **"Run workflow"**

**Via Terraform:**
```bash
cd Terraform/cluster
terraform destroy -auto-approve
```

### Delete S3 Backend Bucket

```bash
cd Terraform/backend-bucket
terraform destroy -auto-approve
```

---

## Project Structure

```
project-nodejs-app/
├── .github/workflows/          # GitHub Actions CI/CD pipelines
│   ├── create_api.yaml         # Build and push API image to ECR
│   ├── create_web.yaml         # Build and push Web image to ECR
│   ├── create_cluster.yaml     # Create EKS cluster with Terraform
│   ├── destroy_cluster.yaml    # Destroy EKS cluster
│   ├── deploy_application.yaml # Deploy full stack with Helm
│   ├── deploy_argocd.yaml      # Deploy ArgoCD for GitOps
│   └── deploy_jenkins.yaml     # Deploy Jenkins for CI/CD
├── ArgoCD/                     # ArgoCD application manifests
│   ├── api_app.yaml            # API application definition
│   ├── web_app.yaml            # Web application definition
│   ├── mysql_app.yaml          # MySQL application definition
│   ├── nodejs-app-stack.yaml   # App of Apps (manages all)
│   ├── README.md               # ArgoCD documentation
│   └── QUICK_START.md          # Quick deployment guide
├── Kubernetes-Helm/            # Helm charts for applications
│   ├── api/                    # API Helm chart
│   │   ├── Chart.yaml
│   │   ├── values.yaml
│   │   └── templates/
│   ├── web/                    # Web Helm chart
│   │   ├── Chart.yaml
│   │   ├── values.yaml
│   │   └── templates/
│   └── mysql/                  # MySQL Helm chart
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
├── Terraform/                  # Infrastructure as Code
│   ├── backend-bucket/         # S3 bucket for Terraform state
│   ├── cluster/                # EKS cluster configuration
│   ├── github-oidc-policy/     # GitHub OIDC authentication
│   ├── helm-deploy/            # Helm deployment module
│   └── modules/                # Reusable Terraform modules
├── Jenkins-Deployment/         # Jenkins CI/CD configuration
│   ├── Jenkinsfile             # Jenkins pipeline definition
│   └── web/                    # Web-specific Jenkins config
└── README.md                   # This file
```


### External Links

- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Helm Documentation](https://helm.sh/docs/)
- [ArgoCD Documentation](https://argo-cd.readthedocs.io/)
- [Jenkins Documentation](https://www.jenkins.io/doc/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)

---


