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
  default     = true
}

variable "values" {
  description = "Map of values to pass to the Helm chart"
  type        = map(string)
  default     = {}
}

variable "sensitive_values" {
  description = "Map of sensitive values to pass to the Helm chart"
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "wait" {
  description = "Wait for resources to be ready"
  type        = bool
  default     = true
}

variable "timeout" {
  description = "Timeout for Helm operations in seconds"
  type        = number
  default     = 300
}

variable "force_update" {
  description = "Force resource update through delete/recreate"
  type        = bool
  default     = false
}

variable "recreate_pods" {
  description = "Recreate pods on update"
  type        = bool
  default     = false
}
