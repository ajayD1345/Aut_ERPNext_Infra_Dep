# ==========================
# Input Variables for ALB Module
# ==========================
variable "project_name" {}
variable "environment" {}

# ALB settings
variable "alb_internal" {}
variable "alb_enable_deletion_protection" {}
variable "security_group_ids" {}
variable "subnet_ids" {}
variable "vpc_id" {}

# Target Group configuration
variable "alb_target_port" {}
variable "alb_target_protocol" {}

# Health Check configuration
variable "alb_health_check_path" {}
variable "alb_health_check_protocol" {}
variable "alb_health_check_matcher" {}
variable "alb_health_check_interval" {}
variable "alb_health_check_healthy_threshold" {}
variable "alb_health_check_unhealthy_threshold" {}

# Listener configuration
variable "alb_listener_port" {}
variable "alb_listener_protocol" {}
