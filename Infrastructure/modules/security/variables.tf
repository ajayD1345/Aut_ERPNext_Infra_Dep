######################################
# General Variables
######################################
variable "project_name" {}
variable "environment" {}
variable "vpc_id" {}

######################################
# Common Networking Variables
######################################
variable "ingress_protocol" {}
variable "outbound_protocol" {}
variable "outbound_from_port" {}
variable "outbound_to_port" {}
variable "outbound_cidr_blocks" {}
variable "ingress_cidr_blocks" {}

######################################
# Bastion Host Variables
######################################
variable "ingress_ssh_from_port" {}
variable "ingress_ssh_to_port" {}
variable "admin_cidr_blocks" {}

######################################
# ALB Variables
######################################
variable "ingress_alb_http_from_port" {}
variable "ingress_alb_http_to_port" {}
variable "ingress_alb_https_from_port" {}
variable "ingress_alb_https_to_port" {}

######################################
# RDS Variables
######################################
variable "ingress_rds_from_port" {}
variable "ingress_rds_to_port" {}

