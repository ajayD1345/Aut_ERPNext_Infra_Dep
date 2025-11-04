output "bastion_sg_id" {
  description = "Security Group ID for the Bastion host"
  value       = aws_security_group.bastion_sg.id
}

output "alb_sg_id" {
  description = "Security Group ID for the Application Load Balancer"
  value       = aws_security_group.alb_sg.id
}

output "app_sg_id" {
  description = "Security Group ID for the Application (EKS nodes or EC2 instances)"
  value       = aws_security_group.app_sg.id
}

output "rds_sg_id" {
  description = "Security Group ID for the RDS database"
  value       = aws_security_group.rds_sg.id
}
