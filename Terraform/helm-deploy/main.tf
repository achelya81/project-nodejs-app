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
    # Backend configuration will be provided via backend-config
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

# Deploy Helm chart using the reusable module
module "app_helm" {
  source = "../modules/helm"

  release_name     = var.release_name
  chart_path       = var.chart_path
  namespace        = var.namespace
  create_namespace = false

  # Only pass image overrides if provided (for API/Web)
  values = var.image_repository != "" ? {
    "deployment.image.repository" = var.image_repository
    "deployment.image.tag"        = var.image_tag
  } : {}

  # No sensitive values needed - charts use their own defaults
  sensitive_values = {}
}
