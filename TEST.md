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

