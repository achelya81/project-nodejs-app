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

  dynamic "set" {
    for_each = var.values
    content {
      name  = set.key
      value = set.value
    }
  }

  dynamic "set_sensitive" {
    for_each = nonsensitive(var.sensitive_values)
    content {
      name  = set_sensitive.key
      value = tostring(set_sensitive.value)
    }
  }

  wait             = var.wait
  timeout          = var.timeout
  force_update     = var.force_update
  recreate_pods    = var.recreate_pods
  cleanup_on_fail  = true
  atomic           = false
  replace          = false
  max_history      = 10
}
