output "release_name" {
  description = "Helm release name"
  value       = module.api_helm.release_name
}

output "release_namespace" {
  description = "Helm release namespace"
  value       = module.api_helm.release_namespace
}

output "release_status" {
  description = "Helm release status"
  value       = module.api_helm.release_status
}

output "release_version" {
  description = "Helm release version"
  value       = module.api_helm.release_version
}

output "cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = data.aws_eks_cluster.cluster.endpoint
}
