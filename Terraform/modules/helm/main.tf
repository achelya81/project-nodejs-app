terraform {
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.12"
    }
  }
}

resource "helm_release" "app" {
  name             = var.release_name
  chart            = var.chart_path
  namespace        = var.namespace
  create_namespace = var.create_namespace

  # Override specific values if provided
  dynamic "set" {
    for_each = var.values
    content {
      name  = set.key
      value = set.value
    }
  }

  # Helm operation settings
  wait            = true
  timeout         = 300
  cleanup_on_fail = true
  atomic          = false
  replace         = false
  max_history     = 10
}
