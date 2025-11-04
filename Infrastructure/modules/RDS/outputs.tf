output "db_endpoint" {
  value       = aws_db_instance.this.endpoint
  description = "RDS instance endpoint"
}

output "db_arn" {
  value       = aws_db_instance.this.arn
  description = "RDS instance ARN"
}

output "db_name" {
  value       = aws_db_instance.this.db_name
  description = "Database name"
}
