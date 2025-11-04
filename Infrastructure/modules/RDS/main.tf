# ==========================================
# 🐘 AWS RDS PostgreSQL Module
# ==========================================
# 👉 For production:
# - Set multi_az = true
# - Enable deletion_protection
# - Use strong password and IAM auth if possible
# ==========================================

resource "aws_db_subnet_group" "this" {
  name       = "${var.db_name}-subnet-group"
  subnet_ids = var.private_subnet_ids
  tags = {
    Name = "${var.db_name}-subnet-group"
  }
}

resource "aws_db_parameter_group" "this" {
  name        = "${var.db_name}-param-group"
  family      = var.family
  description = "Custom parameter group for ${var.db_name}"

  dynamic "parameter" {
    for_each = var.parameters
    content {
      name  = parameter.value.name
      value = parameter.value.value
    }
  }
}

resource "aws_db_instance" "this" {
  identifier              = var.db_name
  engine                  = var.engine
  engine_version          = var.engine_version
  instance_class          = var.instance_class
  allocated_storage       = var.allocated_storage
  storage_type            = var.storage_type
  db_name                 = var.db_name
  username                = var.db_username
  password                = var.db_password
  port                    = var.db_port
  db_subnet_group_name    = aws_db_subnet_group.this.name
  vpc_security_group_ids  = var.security_group_ids
  parameter_group_name    = aws_db_parameter_group.this.name
  publicly_accessible     = var.publicly_accessible
  multi_az                = var.multi_az
  backup_retention_period = var.backup_retention
  skip_final_snapshot     = var.skip_final_snapshot
  performance_insights_enabled = var.performance_insights_enabled
  deletion_protection          = var.deletion_protection
  iam_database_authentication_enabled = var.db_iam_auth
  monitoring_interval          = var.monitoring_interval

  tags = {
    Name        = var.db_name
    Environment = var.environment
  }
}
