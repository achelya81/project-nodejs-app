resource "aws_eks_cluster" "alexander" {
  name     = var.cluster_name
  role_arn = var.cluster_role_arn
  version  = var.cluster_version

  vpc_config {
    subnet_ids              = var.subnet_ids
    security_group_ids      = [var.cluster_security_group_id]
    endpoint_private_access = var.endpoint_private_access
    endpoint_public_access  = var.endpoint_public_access
    public_access_cidrs     = var.public_access_cidrs
  }

  access_config {
    authentication_mode                         = "API_AND_CONFIG_MAP"
    # Set to true to automatically grant admin access to the IAM principal creating the cluster
    # Set to false if you want to explicitly manage access via cluster_creator_user variable
    bootstrap_cluster_creator_admin_permissions = true
  }

  enabled_cluster_log_types = var.enable_cluster_log_types

  tags = merge(
    var.tags,
    {
      Name = var.cluster_name
    }
  )
}

resource "aws_eks_node_group" "alexander" {
  cluster_name    = aws_eks_cluster.alexander.name
  node_group_name = "${var.cluster_name}-${var.node_group_name}"
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.subnet_ids

  scaling_config {
    desired_size = var.node_desired_size
    min_size     = var.node_min_size != null ? var.node_min_size : max(1, var.node_desired_size - 1)
    max_size     = var.node_max_size != null ? var.node_max_size : var.node_desired_size + 2
  }

  instance_types = var.node_instance_types
  disk_size      = var.node_disk_size

  tags = merge(
    var.tags,
    {
      Name = "${var.cluster_name}-${var.node_group_name}"
    }
  )

  depends_on = [
    aws_eks_cluster.alexander
  ]
}

# OIDC Provider for IRSA (IAM Roles for Service Accounts)
data "tls_certificate" "cluster" {
  url = aws_eks_cluster.alexander.identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "cluster" {
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.cluster.certificates[0].sha1_fingerprint]
  url             = aws_eks_cluster.alexander.identity[0].oidc[0].issuer

  tags = merge(
    var.tags,
    {
      Name = "${var.cluster_name}-oidc-provider"
    }
  )
}

# Get current AWS caller identity
data "aws_caller_identity" "current" {}

# EKS Access Entry for the IAM principal that creates the cluster
resource "aws_eks_access_entry" "cluster_creator" {
  count = var.cluster_creator_user != "" ? 1 : 0

  cluster_name      = aws_eks_cluster.alexander.name
  principal_arn     = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:user/${var.cluster_creator_user}"
  type              = "STANDARD"
  kubernetes_groups = []

  depends_on = [aws_eks_cluster.alexander]
}

# Associate cluster admin policy with the access entry
resource "aws_eks_access_policy_association" "cluster_creator_admin" {
  count = var.cluster_creator_user != "" ? 1 : 0

  cluster_name  = aws_eks_cluster.alexander.name
  principal_arn = aws_eks_access_entry.cluster_creator[0].principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [aws_eks_access_entry.cluster_creator]
}

# EKS Access Entry for Bastion VM IAM Role
resource "aws_eks_access_entry" "bastion_vm_role" {
  count = var.bastion_vm_role_name != "" ? 1 : 0

  cluster_name      = aws_eks_cluster.alexander.name
  principal_arn     = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${var.bastion_vm_role_name}"
  type              = "STANDARD"
  kubernetes_groups = []

  depends_on = [aws_eks_cluster.alexander]
}

# Associate cluster admin policy with Bastion VM role
resource "aws_eks_access_policy_association" "bastion_vm_role_admin" {
  count = var.bastion_vm_role_name != "" ? 1 : 0

  cluster_name  = aws_eks_cluster.alexander.name
  principal_arn = aws_eks_access_entry.bastion_vm_role[0].principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [aws_eks_access_entry.bastion_vm_role]
}
