variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}

# VPC Variables
variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
}

variable "availability_zones" {
  description = "List of availability zones (auto-generated if not provided)"
  type        = list(string)
  default     = []
}

variable "az_count" {
  description = "Number of availability zones to use"
  type        = number
  default     = 2
  validation {
    condition     = var.az_count >= 2 && var.az_count <= 6
    error_message = "Az_count must be between 2 and 6 for high availability."
  }
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for private subnets"
  type        = bool
  default     = true
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in VPC"
  type        = bool
  default     = true
}

variable "enable_dns_support" {
  description = "Enable DNS support in VPC"
  type        = bool
  default     = true
}

# Security Variables
variable "ingress_ports" {
  description = "List of port numbers to allow ingress (defaults: tcp, 0.0.0.0/0, auto-description)"
  type        = list(number)
  default     = []
}

# EKS Variables
variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version to use for the EKS cluster"
  type        = string
  default     = "1.28"
}

variable "node_group_name" {
  description = "Name of the EKS node group"
  type        = string
  default     = "default"
}

variable "node_desired_size" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 2
}

variable "node_min_size" {
  description = "Minimum number of worker nodes (auto-calculated based on desired size)"
  type        = number
  default     = null
}

variable "node_max_size" {
  description = "Maximum number of worker nodes (auto-calculated based on desired size)"
  type        = number
  default     = null
}

variable "node_instance_types" {
  description = "List of instance types for the node group"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_disk_size" {
  description = "Disk size in GiB for worker nodes"
  type        = number
  default     = 20
}

variable "enable_cluster_log_types" {
  description = "List of control plane logging types to enable"
  type        = list(string)
  default     = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
}

variable "endpoint_private_access" {
  description = "Enable private API server endpoint"
  type        = bool
  default     = true
}

variable "endpoint_public_access" {
  description = "Enable public API server endpoint"
  type        = bool
  default     = true
}

variable "bastion_vm_ip" {
  description = "Bastion VM's public IP address in CIDR format (e.g., 1.2.3.4/32) - EKS cluster will be accessible only from this IP"
  type        = string
  default     = ""
  validation {
    condition     = var.bastion_vm_ip == "" || can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}/[0-9]{1,2}$", var.bastion_vm_ip))
    error_message = "Bastion VM IP must be in CIDR format (e.g., 1.2.3.4/32)."
  }
}

variable "github_actions_cidrs" {
  description = "List of GitHub Actions IP ranges for CI/CD access"
  type        = list(string)
  default     = []
}

variable "cluster_creator_user" {
  description = "IAM user name that should have admin access to the cluster (leave empty to skip)"
  type        = string
  default     = ""
}

variable "bastion_vm_role_name" {
  description = "IAM role name attached to Bastion VM for EKS cluster access (leave empty to skip)"
  type        = string
  default     = ""
}
