######################################
# Bastion Host Security Group
######################################
resource "aws_security_group" "bastion_sg" {
  name        = "${var.project_name}-bastion-sg"
  description = "Security group for Bastion host"
  vpc_id      = var.vpc_id

  # Allow SSH from your local IP
  ingress {
    description = "SSH from admin"
    from_port   = var.ingress_ssh_from_port
    to_port     = var.ingress_ssh_to_port
    protocol    = var.ingress_protocol
    cidr_blocks = var.admin_cidr_blocks # e.g. ["YOUR_PUBLIC_IP/32"]
  }

  # Allow outbound to internal network and internet
  egress {
    from_port   = var.outbound_from_port
    to_port     = var.outbound_to_port
    protocol    = var.outbound_protocol
    cidr_blocks = var.outbound_cidr_blocks
  }

  tags = {
    Name        = "${var.project_name}-bastion-sg"
    Environment = var.environment
  }
}

######################################
# Application Node Security Group
######################################
resource "aws_security_group" "app_sg" {
  name        = "${var.project_name}-app-sg"
  description = "Security group for ERPNext application servers"
  vpc_id      = var.vpc_id

  # Allow inbound from ALB (HTTP/HTTPS)
  ingress {
    description = "HTTP from ALB"
    from_port   = var.ingress_alb_http_from_port
    to_port     = var.ingress_alb_http_to_port
    protocol    = var.ingress_protocol
    security_groups = [aws_security_group.alb_sg.id]
  }

  ingress {
    description = "HTTPS from ALB"
    from_port   = var.ingress_alb_https_from_port
    to_port     = var.ingress_alb_https_to_port
    protocol    = var.ingress_protocol
    security_groups = [aws_security_group.alb_sg.id]
  }

 # Allow outbound traffic to backend targets (EKS, etc.)
  egress {
    from_port   = var.outbound_from_port
    to_port     = var.outbound_to_port
    protocol    = var.outbound_protocol
    cidr_blocks = var.outbound_cidr_blocks
  }

  tags = {
    Name        = "${var.project_name}-app-sg"
    Environment = var.environment
  }
}

######################################
# ALB Security Group
######################################
resource "aws_security_group" "alb_sg" {
  name        = "${var.project_name}-alb-sg"
  description = "Security group for Application Load Balancer"
  vpc_id      = var.vpc_id

  # Allow inbound HTTP and HTTPS from the internet
  ingress {
    description = "HTTP"
    from_port   = var.ingress_alb_http_from_port
    to_port     = var.ingress_alb_http_to_port
    protocol    = var.ingress_protocol
    cidr_blocks = var.ingress_cidr_blocks
  }

  ingress {
    description = "HTTPS"
    from_port   = var.ingress_alb_https_from_port
    to_port     = var.ingress_alb_https_to_port
    protocol    = var.ingress_protocol
    cidr_blocks = var.ingress_cidr_blocks
  }

  # Outbound to App Servers
  egress {
    from_port   = var.outbound_from_port
    to_port     = var.outbound_to_port
    protocol    = var.outbound_protocol
    cidr_blocks = var.outbound_cidr_blocks
  }

  tags = {
    Name        = "${var.project_name}-alb-sg"
    Environment = var.environment
  }
}

######################################
# RDS Security Group
######################################
resource "aws_security_group" "rds_sg" {
  name        = "${var.project_name}-rds-sg"
  description = "Security group for RDS PostgreSQL"
  vpc_id      = var.vpc_id

  # Allow DB connection only from App Server SG
  ingress {
    description     = "PostgreSQL from App"
    from_port       = var.ingress_rds_from_port
    to_port         = var.ingress_rds_to_port
    protocol        = var.ingress_protocol
    security_groups = [aws_security_group.app_sg.id]
  }

  # Outbound internal communications
  egress {
    from_port   = var.outbound_from_port
    to_port     = var.outbound_to_port
    protocol    = var.outbound_protocol
    cidr_blocks = var.outbound_cidr_blocks
  }

  tags = {
    Name        = "${var.project_name}-rds-sg"
    Environment = var.environment
  }
}

