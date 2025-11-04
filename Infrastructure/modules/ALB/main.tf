# ==========================================
# ⚖️ AWS Application Load Balancer (ALB) Module
# ==========================================
# This module creates:
# - An Application Load Balancer (ALB)
# - A Target Group
# - A Listener for HTTP traffic
#
# 👉 To make it production-ready:
# - Set `internal` to true if using internal load balancing (private apps)
# - Set `enable_deletion_protection` to true to avoid accidental deletion
# - Add HTTPS listener with ACM certificate for secure traffic
# ==========================================

resource "aws_lb" "app_alb" {
  name                       = "${var.project_name}-alb"
  internal                   = var.alb_internal
  load_balancer_type          = "application"
  security_groups             = var.security_group_ids
  subnets                     = var.subnet_ids
  enable_deletion_protection  = var.alb_enable_deletion_protection

  tags = {
    Name        = "${var.project_name}-alb"
    Environment = var.environment
  }
}

resource "aws_lb_target_group" "app_tg" {
  name     = "${var.project_name}-tg"
  port     = var.alb_target_port
  protocol = var.alb_target_protocol
  vpc_id   = var.vpc_id

  health_check {
    path                = var.alb_health_check_path
    protocol            = var.alb_health_check_protocol
    matcher             = var.alb_health_check_matcher
    interval            = var.alb_health_check_interval
    healthy_threshold   = var.alb_health_check_healthy_threshold
    unhealthy_threshold = var.alb_health_check_unhealthy_threshold
  }

  tags = {
    Name        = "${var.project_name}-tg"
    Environment = var.environment
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app_alb.arn
  port              = var.alb_listener_port
  protocol          = var.alb_listener_protocol

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tg.arn
  }
}
