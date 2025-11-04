# ==========================================
# ☸️ AWS EKS Cluster + Node Group Module
# ==========================================
# 👉 For demo:
# - Keep small instance type & minimal node count
# - Disable Fargate or large scaling groups
# ==========================================

resource "aws_eks_cluster" "main" {
  name     = "${var.project_name}-${var.environment}-eks"
  role_arn = var.eks_cluster_role.arn

  vpc_config {
    subnet_ids = var.private_subnet_ids
  }

  tags = {
    Name        = "${var.project_name}-eks-cluster"
    Environment = var.environment
  }
}

resource "aws_eks_node_group" "default" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${var.project_name}-${var.environment}-node-group"
  node_role_arn   = var.eks_node_role.arn
  subnet_ids      = var.private_subnet_ids

  scaling_config {
    desired_size = var.node_desired
    max_size     = var.node_max
    min_size     = var.node_min
  }

  instance_types = var.instance_types

  tags = {
    Name        = "${var.project_name}-eks-node-group"
    Environment = var.environment
  }

  depends_on = [
    aws_iam_role_policy_attachment.node_AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.node_AmazonEC2ContainerRegistryReadOnly,
    aws_iam_role_policy_attachment.node_AmazonEKS_CNI_Policy
  ]
}
