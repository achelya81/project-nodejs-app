variable "release_name" {
  description = "Name of the Helm release"
  type        = string
}

variable "chart_path" {
  description = "Path to the Helm chart"
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace"
  type        = string
  default     = "default"
}

variable "create_namespace" {
  description = "Create namespace if it doesn't exist"
  type        = bool
  default     = false
}

variable "values" {
  description = "Map of values to override in the Helm chart"
  type        = map(string)
  default     = {}
}

variable "sensitive_values" {
  description = "Map of sensitive values to override in the Helm chart"
  type        = map(string)
  default     = {}
  sensitive   = true
}
