variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "release_name" {
  description = "Helm release name (mysql, api, web)"
  type        = string
}

variable "chart_path" {
  description = "Path to Helm chart"
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace"
  type        = string
  default     = "nodejs"
}

variable "image_repository" {
  description = "Docker image repository (only for API/Web)"
  type        = string
  default     = ""
}

variable "image_tag" {
  description = "Docker image tag (only for API/Web)"
  type        = string
  default     = "latest"
}
