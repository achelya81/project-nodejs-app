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

# Determine if this is a MySQL deployment
locals {
  is_mysql = var.database_host == "unused"
  
  # Prepare sensitive values based on deployment type
  mysql_secrets = {
    "secret.data.rootPassword" = var.mysql_root_password != "" ? var.mysql_root_password : var.database_password
    "secret.data.user"         = var.database_user
    "secret.data.password"     = var.database_password
  }
  
  app_secrets = {
    "secret.data.dbUser"     = var.database_user
    "secret.data.dbPassword" = var.database_password
  }
}

# Deploy Helm chart (api, web, or mysql)
module "app_helm" {
  source = "../modules/helm"

  release_name     = var.release_name
  chart_path       = var.chart_path
  namespace        = var.namespace
  create_namespace = var.create_namespace

  # Dynamically build values based on what's provided
  values = merge(
    {
      "environment"    = var.environment
      "namespace.name" = var.namespace
    },
    # Deployment values (for api/web)
    var.deployment_name != "" ? {
      "deployment.name"              = var.deployment_name
      "deployment.replicas"          = tostring(var.replicas)
      "deployment.image.repository"  = var.image_repository
      "deployment.image.tag"         = var.image_tag
      "deployment.containerPort"     = tostring(var.container_port)
    } : {},
    # StatefulSet values (for mysql)
    var.deployment_name == "" ? {
      "statefulset.name"             = var.release_name
      "statefulset.replicas"         = tostring(var.replicas)
      "statefulset.image.repository" = var.image_repository
      "statefulset.image.tag"        = var.image_tag
      "statefulset.containerPort"    = tostring(var.container_port)
    } : {},
    # Service values (common)
    {
      "service.name"       = var.service_name
      "service.type"       = var.service_type
      "service.port"       = tostring(var.service_port)
      "service.targetPort" = tostring(var.service_target_port)
    },
    # Ingress values (for api/web only)
    var.ingress_name != "unused" ? {
      "ingress.name"      = var.ingress_name
      "ingress.className" = var.ingress_class
      "ingress.path"      = var.ingress_path
    } : {},
    # ConfigMap values
    {
      "configmap.name" = var.configmap_name
    },
    # ConfigMap data for api/web
    var.database_host != "unused" ? {
      "configmap.data.port"     = tostring(var.app_port)
      "configmap.data.database" = var.database_name
      "configmap.data.dbHost"   = var.database_host
      "configmap.data.dbPort"   = var.database_port
    } : {},
    # ConfigMap data for web (API host)
    var.database_host != "unused" && var.database_name == "unused" ? {
      "configmap.data.apiHost" = var.database_host
    } : {},
    # ConfigMap data for mysql
    var.database_host == "unused" ? {
      "configmap.data.database" = var.database_name
    } : {},
    # Secret name (common)
    {
      "secret.name" = var.secret_name
    }
  )

  # Sensitive values - use locals to avoid conditional issues
  sensitive_values = local.is_mysql ? local.mysql_secrets : local.app_secrets

  wait          = var.wait
  timeout       = var.timeout
  force_update  = var.force_update
  recreate_pods = var.recreate_pods
}
