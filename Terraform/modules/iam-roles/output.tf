output "eks_cluster_role_arn" {
  description = "ARN of the EKS cluster IAM role"
  value       = var.oidc_provider_arn == "" ? aws_iam_role.eks_cluster[0].arn : ""
}

output "eks_nodes_role_arn" {
  description = "ARN of the EKS node group IAM role"
  value       = var.oidc_provider_arn == "" ? aws_iam_role.eks_nodes[0].arn : ""
}

output "aws_load_balancer_controller_role_arn" {
  description = "ARN of the AWS Load Balancer Controller IAM role"
  value       = var.oidc_provider_arn != "" ? aws_iam_role.aws_load_balancer_controller[0].arn : ""
}

output "ebs_csi_driver_role_arn" {
  description = "ARN of the EBS CSI Driver IAM role"
  value       = var.oidc_provider_arn != "" ? aws_iam_role.ebs_csi_driver[0].arn : ""
}
