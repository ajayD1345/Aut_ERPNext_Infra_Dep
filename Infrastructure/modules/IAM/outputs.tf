output "eks_cluster_role_arn" {
  value       = aws_iam_role.eks_cluster_role.arn
  description = "IAM Role ARN for EKS Cluster"
}

output "eks_node_role_arn" {
  value       = aws_iam_role.eks_node_role.arn
  description = "IAM Role ARN for ERPNext App Node"
}

output "s3_logs_backup_policy_arn" {
  value       = aws_iam_policy.s3_logs_backup_policy.arn
  description = "IAM Policy ARN for S3 Logs/Backups"
}
