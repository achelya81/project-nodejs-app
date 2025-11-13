terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.12"
    }
  }

  backend "s3" {
    # Backend configuration will be provided via backend-config file
  }
}

provider "aws" {
  region = var.region
}

# Get EKS cluster information
data "aws_eks_cluster" "cluster" {
  name = var.cluster_name
}

data "aws_eks_cluster_auth" "cluster" {
  name = var.cluster_name
}

# Configure Helm provider
provider "helm" {
  kubernetes {
    host                   = data.aws_eks_cluster.cluster.endpoint
    cluster_ca_certificate = base64decode(data.aws_eks_cluster.cluster.certificate_authority[0].data)
    token                  = data.aws_eks_cluster_auth.cluster.token
  }
}

# Deploy API Helm chart
module "api_helm" {
  source = "../modules/helm"

  release_name     = var.release_name
  chart_path       = var.chart_path
  namespace        = var.namespace
  create_namespace = var.create_namespace

  values = {
    "environment"                      = var.environment
    "namespace.name"                   = var.namespace
    "deployment.name"                  = var.deployment_name
    "deployment.replicas"              = tostring(var.replicas)
    "deployment.image.repository"      = var.image_repository
    "deployment.image.tag"             = var.image_tag
    "deployment.containerPort"         = tostring(var.container_port)
    "service.name"                     = var.service_name
    "service.type"                     = var.service_type
    "service.port"                     = tostring(var.service_port)
    "service.targetPort"               = tostring(var.service_target_port)
    "ingress.name"                     = var.ingress_name
    "ingress.className"                = var.ingress_class
    "ingress.path"                     = var.ingress_path
    "configmap.name"                   = var.configmap_name
    "configmap.data.port"              = tostring(var.app_port)
    "configmap.data.database"          = var.database_name
    "configmap.data.dbHost"            = var.database_host
    "configmap.data.dbPort"            = var.database_port
    "secret.name"                      = var.secret_name
  }

  sensitive_values = {
    "secret.data.dbUser"     = var.database_user
    "secret.data.dbPassword" = var.database_password
  }

  wait          = var.wait
  timeout       = var.timeout
  force_update  = var.force_update
  recreate_pods = var.recreate_pods
}
