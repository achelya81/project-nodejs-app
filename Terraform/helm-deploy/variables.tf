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
  description = "Helm release name"
  type        = string
  default     = "api"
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

variable "create_namespace" {
  description = "Create namespace if it doesn't exist"
  type        = bool
  default     = true
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "dev"
}

# Deployment variables
variable "deployment_name" {
  description = "Deployment name"
  type        = string
  default     = "api"
}

variable "replicas" {
  description = "Number of replicas"
  type        = number
  default     = 2
}

variable "image_repository" {
  description = "Docker image repository"
  type        = string
}

variable "image_tag" {
  description = "Docker image tag"
  type        = string
  default     = "latest"
}

variable "container_port" {
  description = "Container port"
  type        = number
  default     = 3000
}

# Service variables
variable "service_name" {
  description = "Service name"
  type        = string
  default     = "api-service"
}

variable "service_type" {
  description = "Service type"
  type        = string
  default     = "ClusterIP"
}

variable "service_port" {
  description = "Service port"
  type        = number
  default     = 80
}

variable "service_target_port" {
  description = "Service target port"
  type        = number
  default     = 3000
}

# Ingress variables
variable "ingress_name" {
  description = "Ingress name"
  type        = string
  default     = "api-ingress"
}

variable "ingress_class" {
  description = "Ingress class"
  type        = string
  default     = "alb"
}

variable "ingress_path" {
  description = "Ingress path"
  type        = string
  default     = "/api"
}

# ConfigMap variables
variable "configmap_name" {
  description = "ConfigMap name"
  type        = string
  default     = "api-config"
}

variable "app_port" {
  description = "Application port"
  type        = number
  default     = 3000
}

variable "database_name" {
  description = "Database name"
  type        = string
  default     = "myapp"
}

variable "database_host" {
  description = "Database host"
  type        = string
  default     = "mysql-service.nodejs.svc.cluster.local"
}

variable "database_port" {
  description = "Database port"
  type        = string
  default     = "3306"
}

# Secret variables
variable "secret_name" {
  description = "Secret name"
  type        = string
  default     = "api-secret"
}

variable "database_user" {
  description = "Database user"
  type        = string
  default     = "appuser"
  sensitive   = true
}

variable "database_password" {
  description = "Database password"
  type        = string
  default     = "apppassword"
  sensitive   = true
}

variable "mysql_root_password" {
  description = "MySQL root password (for mysql deployment only)"
  type        = string
  default     = "unused"
  sensitive   = true
}

# Helm operation variables
variable "wait" {
  description = "Wait for resources to be ready"
  type        = bool
  default     = true
}

variable "timeout" {
  description = "Timeout in seconds"
  type        = number
  default     = 300
}

variable "force_update" {
  description = "Force resource update"
  type        = bool
  default     = false
}

variable "recreate_pods" {
  description = "Recreate pods on update"
  type        = bool
  default     = false
}
