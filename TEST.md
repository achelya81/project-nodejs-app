## Connect to EKS
✅ aws eks update-kubeconfig --region us-east-1 --name my-eks-cluster


## Notes
- If run SQL server on VM you nedd to: 
install mysqlserver - sudo apt install mysql-server -y
sudo vi /etc/mysql/mysql.conf.d/mysqld.conf 
change bind-adress: 0.0.0.0
restart mysql server 


##  Documentation
- give IAM Roles in AWS to USER and generate AWS_ACCESS that must be uploaded to GithUb Secretes(or Enviourment)
- Install DOcker runtime (possible temporary step, only needed for image createion)
- Install on bastion: sudo apt install awscli, sudo apt install kubectl
- create Role(that give access to EKS cluster) and added that Role to my Bastion VM
- Install kubectl on Ubuntu VM Bastion
- connect to EKS cluster from VM: aws eks --region <region> update-kubeconfig --name <cluster-name>  (check all availabele clusters): 
   kubectl config get-contexts
   kubectl config get-clusters

- delete cluster:
   kubectl config delete-context my-eks-cluster
   kubectl config delete-cluster <cluster_name> (kubectl config get-clusters)


- Install Helm on Bastion VM
    wget https://get.helm.sh/helm-v4.0.0-rc.1-linux-amd64.tar.gz # Replace with the desired version
    tar -zxvf helm-v4.0.0-rc.1-linux-amd64.tar.gz
    sudo mv linux-amd64/helm /usr/local/bin/helm
    helm version *(check Helm version)


### Configuration of project:
 - Remote .state file on s3 bucket - all deployed with terraform with modules
 - Custom VPC, 2 private subnets, 2 public subnets, 2 AZ
 - Self-managed Node group: 1 master, 2 worker
 - Persistent storage with AWS EBS CSI driver (gp3 volumes)
 - Centralized StorageClass configuration across all Helm charts


Credentials to Jenkins:
Step 1: Create GitHub Personal Access Token
Go to GitHub: Settings → Developer settings → Personal access tokens → Tokens (classic)
Click Generate new token (classic)
Give it a name: Jenkins CD Pipeline
Select scopes:
✅ repo (Full control of private repositories)
Click Generate token
Copy the token (you won't see it again!)
Step 2: Add Token to Jenkins
Open Jenkins UI: http://localhost:8080
Go to: Manage Jenkins → Credentials → System → Global credentials
Click Add Credentials
Fill in:
Kind: Username with password
Scope: Global
Username: Your GitHub username
Password: The Personal Access Token you just created
ID: github-token (must match exactly!)
Description: GitHub Personal Access Token
Click Create


Deploy MySQL from Kubernetes-Helm:
argocd app create mysql \
  --repo https://github.com/YOUR_ORG/YOUR_REPO.git \
  --path Kubernetes-Helm/mysql \
  --dest-server https://kubernetes.default.svc \
  --dest-namespace nodejs \
  --sync-policy automated


```vbnet
                   VPC: 10.0.0.0/16
  ┌────────────────────────────────────────────┐
  │                                            │
  │            AZ-1                  AZ-2      │
  │   (us-east-1a)             (us-east-1b)    │
  │                                            │
  │  ┌───────────────┐       ┌───────────────┐ │
  │  │ Public Subnet │       │ Public Subnet │ │
  │  │ 10.0.1.0/24   │       │ 10.0.2.0/24   │ │
  │  │ IGW / NAT GW  │       │ IGW / NAT GW  │ │
  │  └───────────────┘       └───────────────┘ │
  │       │                       │            │
  │       │                       │            │
  │  ┌───────────────┐       ┌───────────────┐ │
  │  │ Private Subnet│       │ Private Subnet│ │
  │  │ 10.0.101.0/24 │       │ 10.0.102.0/24 │ │
  │  │ Worker Node 1 │       │ Worker Node 2 │ │
  │  └───────────────┘       └───────────────┘ │
  │         │                       │          │
  │         └───> EKS Cluster / Pods <───────┘
  │
  └────────────────────────────────────────────┘
```


```
┌──────────────────────────────────────────────────────────────────┐
│                         Internet                                 │
└────────────────────────────┬─────────────────────────────────────┘
                             │
                             │ HTTP (Port 80)
                             │
                    ┌────────▼────────┐
                    │  Your Laptop    │
                    │   (Browser)     │
                    └────────┬────────┘
                             │
                             │
                    ┌────────▼──────────────────────────────────┐
                    │  AWS Network Load Balancer                │
                    │  (Internet-facing)                        │
                    │  DNS: xxx.elb.amazonaws.com               │
                    │  Port 80 → 3000                           │
                    └────────┬──────────────────────────────────┘
                             │
                             │
        ┌────────────────────┴────────────────────┐
        │         EKS Cluster VPC                 │
        │         (Private Subnets)               │
        │                                         │
        │  ┌──────────────────────────────────┐  │
        │  │  Kubernetes Service              │  │
        │  │  Type: LoadBalancer              │  │
        │  │  Port: 80 → 3000                 │  │
        │  └──────────┬───────────────────────┘  │
        │             │                           │
        │  ┌──────────▼───────────────────────┐  │
        │  │  Pod 1: nodejs-app               │  │
        │  │  Container Port: 3000            │  │
        │  └──────────────────────────────────┘  │
        │                                         │
        │  ┌──────────────────────────────────┐  │
        │  │  Pod 2: nodejs-app               │  │
        │  │  Container Port: 3000            │  │
        │  └──────────────────────────────────┘  │
        └─────────────────────────────────────────┘
```

## Kubernetes Helm Charts

The project includes Helm charts with integrated persistent storage using AWS EBS CSI driver:

### Charts
- **common-storage**: Centralized StorageClass (eks-ebs-gp3) with encryption, 3000 IOPS, 125 MB/s throughput
- **mysql**: StatefulSet with persistent storage enabled by default (5Gi)
- **api**: Deployment with optional persistent storage support
- **web**: Deployment with optional persistent storage support
- **nodejs-app**: Umbrella chart deploying the complete stack

### Quick Start
```bash
cd Kubernetes-Helm/nodejs-app
helm dependency build
helm install nodejs-app . --namespace nodejs --create-namespace
```

### Documentation
- [README.md](Kubernetes-Helm/README.md) - Overview and quick start
- [STORAGE-README.md](Kubernetes-Helm/STORAGE-README.md) - Complete storage architecture
- [DEPLOYMENT-GUIDE.md](Kubernetes-Helm/DEPLOYMENT-GUIDE.md) - Step-by-step deployment
- [ARCHITECTURE.md](Kubernetes-Helm/ARCHITECTURE.md) - Visual architecture diagrams
- [EXAMPLES.md](Kubernetes-Helm/EXAMPLES.md) - 15 practical deployment scenarios
- [VALUES-REFERENCE.md](Kubernetes-Helm/VALUES-REFERENCE.md) - All configurable parameters
- [CHANGES.md](Kubernetes-Helm/CHANGES.md) - Recent changes and migration guide
- [INTEGRATION-SUMMARY.md](Kubernetes-Helm/INTEGRATION-SUMMARY.md) - Complete integration summary

## IAM Roles Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     EKS Cluster                              │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │  Control Plane                                      │    │
│  │  Role: eks-cluster-role                            │    │
│  │  - AmazonEKSClusterPolicy                          │    │
│  │  - AmazonEKSVPCResourceController                  │    │
│  └────────────────────────────────────────────────────┘    │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │  Worker Nodes (EC2)                                │    │
│  │  Role: eks-node-group-role                         │    │
│  │  - AmazonEKSWorkerNodePolicy                       │    │
│  │  - AmazonEKS_CNI_Policy                            │    │
│  │  - AmazonEC2ContainerRegistryPowerUser             │    │
│  │  - CloudWatchAgentServerPolicy                     │    │
│  │  - AmazonEBSCSIDriverPolicy                        │    │
│  │  - Custom Secrets Manager Policy                   │    │
│  │                                                     │    │
│  │  ┌──────────────────────────────────────────┐     │    │
│  │  │  Pods (via IRSA)                         │     │    │
│  │  │                                           │     │    │
│  │  │  ┌────────────────────────────────┐      │     │    │
│  │  │  │ AWS Load Balancer Controller   │      │     │    │
│  │  │  │ Role: aws-lb-controller        │      │     │    │
│  │  │  │ - Create/Manage ALB/NLB        │      │     │    │
│  │  │  │ - Manage Target Groups         │      │     │    │
│  │  │  │ - Configure Security Groups    │      │     │    │
│  │  │  └────────────────────────────────┘      │     │    │
│  │  │                                           │     │    │
│  │  │  ┌────────────────────────────────┐      │     │    │
│  │  │  │ EBS CSI Driver                 │      │     │    │
│  │  │  │ Role: ebs-csi-driver           │      │     │    │
│  │  │  │ - Create/Attach EBS Volumes    │      │     │    │
│  │  │  │ - Manage Snapshots             │      │     │    │
│  │  │  │ - Volume Encryption            │      │     │    │
│  │  │  └────────────────────────────────┘      │     │    │
│  │  │                                           │     │    │
│  │  │  ┌────────────────────────────────┐      │     │    │
│  │  │  │ Your Node.js App               │      │     │    │
│  │  │  │ - Access ECR                   │      │     │    │
│  │  │  │ - Write CloudWatch Logs        │      │     │    │
│  │  │  │ - Read Secrets Manager         │      │     │    │
│  │  │  └────────────────────────────────┘      │     │    │
│  │  │                                           │     │    │
│  │  │  ┌────────────────────────────────┐      │     │    │
│  │  │  │ Database (PostgreSQL/MySQL)    │      │     │    │
│  │  │  │ - Persistent EBS Volume        │      │     │    │
│  │  │  │ - Encrypted Storage            │      │     │    │
│  │  │  └────────────────────────────────┘      │     │    │
│  │  └──────────────────────────────────────────┘     │    │
│  └────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
```



```txt
   ______ _  __     _______           _            
  |  ____| | \ \   / / ____|         | |           
  | |__  | |  \ \_/ / |     ___    __| | ___ _ __  
  |  __| | |   \   /| |    / _ \  / _` |/ _ \ '__| 
  | |____| |____| | | |___| (_) || (_| |  __/ |    
  |______|______|_|  \_____\___/  \__,_|\___|_|    
```  