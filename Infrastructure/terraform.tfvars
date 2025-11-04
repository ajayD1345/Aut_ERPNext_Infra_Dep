# ===========================
# General / Project
# ===========================
aws_region    = "us-east-1"            # AWS region
project_name  = "myproject"
environment   = "dev"

# ===========================
# VPC
# ===========================
vpc_cidr                = "10.0.0.0/16"
destination_cidr_block  = "0.0.0.0/0"

# Public subnets map: keys used by module (public-1, public-2, etc.)
public_subnets = {
  public-1 = {
    cidr = "10.0.1.0/24"
    az   = "us-east-1a"
  }
  public-2 = {
    cidr = "10.0.2.0/24"
    az   = "us-east-1b"
  }
}

# Private subnets map
private_subnets = {
  private-1 = {
    cidr = "10.0.3.0/24"
    az   = "us-east-1a"
  }
  private-2 = {
    cidr = "10.0.4.0/24"
    az   = "us-east-1b"
  }
}

# ===========================
# Security Module (SGs)
# ===========================
# Protocols: keep as strings that modules expect
ingress_protocol     = "tcp"
outbound_protocol    = "-1"                 # -1 for all protocols

# Outbound traffic (allow all)
outbound_from_port   = 0
outbound_to_port     = 0
outbound_cidr_blocks = ["0.0.0.0/0"]

# Ingress from internet (ALB) — widen or restrict as needed
ingress_cidr_blocks = ["0.0.0.0/0"]

# Admin (SSH) allowed CIDRs — replace with your admin IP(s)
admin_cidr_blocks = ["203.0.113.10/32"]  # <-- change this

# Ingress port ranges used by SG rules (numbers)
ingress_ssh_from_port   = 22
ingress_ssh_to_port     = 22

ingress_alb_http_from_port  = 80
ingress_alb_http_to_port    = 80

ingress_alb_https_from_port = 443
ingress_alb_https_to_port   = 443

ingress_rds_from_port = 5432
ingress_rds_to_port   = 5432

# ===========================
# S3 Module
# ===========================
bucket_name          = "${project_name}-${environment}-central-bucket"
prevent_destroy      = false
versioning_status    = "Enabled"   # "Enabled" or "Suspended"
encryption_algorithm = "AES256"    # or "aws:kms"
enable_logging       = false
log_target_bucket    = null         # set to bucket ARN or name for logging target
log_target_prefix    = null
prefixes             = []           # list of prefixes if used

# ===========================
# IAM Module
# ===========================
# s3 bucket name used by IAM policy if needed
s3_bucket_name = bucket_name

# ===========================
# Bastion Host Configuration
# ===========================
ami_id          = "ami-0c55b159cbfafe1f0"  # Amazon Linux 2 (replace for your region)
instance_type   = "t3.micro"
key_name        = "cloudvisionary-keypair"


# ===========================
# EKS Module
# ===========================
# Node group sizing
node_desired   = 2
node_min       = 1
node_max       = 3
instance_types = ["t3.medium"]

# NOTE: iam role ARNs are produced by the IAM module and wired automatically:
# module.iam.eks_cluster_role_arn and module.iam.eks_node_role_arn
# You DO NOT put ARNs here unless you want to override.

# ===========================
# ALB Module
# ===========================
alb_internal                        = false
alb_enable_deletion_protection     = false
alb_target_port                     = 80
alb_target_protocol                 = "HTTP"
alb_listener_port                   = 80
alb_listener_protocol               = "HTTP"
alb_health_check_path               = "/"
alb_health_check_protocol           = "HTTP"
alb_health_check_matcher            = "200"
alb_health_check_interval           = 30
alb_health_check_healthy_threshold  = 2
alb_health_check_unhealthy_threshold = 5

# ===========================
# RDS Module
# ===========================
db_name           = "${project_name}_${environment}_db"
family            = "postgres15"
engine            = "postgres"
engine_version    = "15.2"
instance_class    = "db.t3.micro"
allocated_storage = 20
storage_type      = "gp2"

db_username = "erp_admin"
db_password = "ReplaceThisWithASecretPassword!"  # <-- change this

db_port                  = 5432
publicly_accessible      = false
multi_az                 = false
backup_retention         = 7
skip_final_snapshot      = true
performance_insights_enabled = false
deletion_protection      = false
db_iam_auth              = false
monitoring_interval      = 0

# DB security groups come from security module
# Example usage (in root main.tf): security_group_ids = [module.security_groups.rds_sg_id]

parameters = [
  # { name = "max_connections", value = "200" }
]
# ===========================
# Misc / Defaults
# ===========================
# If you have any additional flags your modules expect
# set them here. For example:
perf_ins_enabled = false

# ===========================
# Optional override test values (use only for testing)
# ===========================
# If you ever need to override IAM-provided ARNs for testing,
# uncomment and set these:
# eks_cluster_role_arn = "arn:aws:iam::123456789012:role/test-eks-cluster-role"
# eks_node_role_arn    = "arn:aws:iam::123456789012:role/test-eks-node-role"
