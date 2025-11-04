############################################
# 🌍 Provider Configuration
############################################
provider "aws" {
  region = var.aws_region
}

############################################
# 🧱 VPC Module
############################################
module "vpc" {
  source                 = "./modules/vpc"
  vpc_cidr               = var.vpc_cidr
  destination_cidr_block = var.destination_cidr_block
  project_name           = var.project_name
  environment            = var.environment
  public_subnets         = var.public_subnets
  private_subnets        = var.private_subnets
}

############################################
# 🛡️ Security Module
############################################
module "security" {
  source               = "./modules/security"
  project_name         = var.project_name
  environment          = var.environment
  vpc_id               = module.vpc.vpc_id
  ingress_protocol     = var.ingress_protocol
  outbound_protocol    = var.outbound_protocol
  outbound_from_port   = var.outbound_from_port
  outbound_to_port     = var.outbound_to_port
  outbound_cidr_blocks = var.outbound_cidr_blocks
  ingress_cidr_blocks  = var.ingress_cidr_blocks
  admin_cidr_blocks    = var.admin_cidr_blocks
  ingress_ssh_from_port   = var.ingress_ssh_from_port
  ingress_ssh_to_port     = var.ingress_ssh_to_port
  ingress_alb_http_from_port  = var.ingress_alb_http_from_port
  ingress_alb_http_to_port    = var.ingress_alb_http_to_port
  ingress_alb_https_from_port = var.ingress_alb_https_from_port
  ingress_alb_https_to_port   = var.ingress_alb_https_to_port
  ingress_rds_from_port       = var.ingress_rds_from_port
  ingress_rds_to_port         = var.ingress_rds_to_port
}

############################################
# 🔐 IAM Module
############################################
module "IAM" {
  source         = "./modules/IAM"
  project_name   = var.project_name
  environment    = var.environment
  s3_bucket_name = module.s3.bucket_name
}

############################################
# 🧱 Bastion
############################################
module "Bastion" {
  source            = "./modules/Bastion"
  project_name      = var.project_name
  environment       = var.environment
  ami_id            = var.bastion_ami_id
  instance_type     = var.bastion_instance_type
  subnet_id         = module.network.public_subnet_ids[0]
  security_group_id = module.security.bastion_sg_id
  key_name          = var.key_name
}

############################################
# ☸️ EKS Module
############################################
module "EKS" {
  source               = "./modules/EKS"
  project_name         = var.project_name
  environment          = var.environment
  private_subnet_ids   = module.vpc.private_subnet_ids
  eks_cluster_role_arn = module.iam.eks_cluster_role_arn
  eks_node_role_arn    = module.iam.app_node_role_arn
  node_desired         = var.node_desired
  node_min             = var.node_min
  node_max             = var.node_max
  instance_types       = var.instance_types
}

############################################
# ⚖️ ALB Module
############################################
module "ALB" {
  source = "./modules/ALB"
  project_name  = var.project_name
  environment   = var.environment
  vpc_id        = module.vpc.vpc_id
  subnet_ids    = module.vpc.public_subnet_ids
  security_group_ids = [module.security_groups.alb_sg_id]
  alb_internal                         = var.alb_internal
  alb_enable_deletion_protection        = var.alb_enable_deletion_protection
  alb_target_port                       = var.alb_target_port
  alb_target_protocol                   = var.alb_target_protocol
  alb_listener_port                     = var.alb_listener_port
  alb_listener_protocol                 = var.alb_listener_protocol
  alb_health_check_path                 = var.alb_health_check_path
  alb_health_check_protocol             = var.alb_health_check_protocol
  alb_health_check_matcher              = var.alb_health_check_matcher
  alb_health_check_interval             = var.alb_health_check_interval
  alb_health_check_healthy_threshold    = var.alb_health_check_healthy_threshold
  alb_health_check_unhealthy_threshold  = var.alb_health_check_unhealthy_threshold
}

############################################
# 🪣 S3 Module
############################################
module "S3" {
  source               = "./modules/S3"
  bucket_name          = var.bucket_name
  environment          = var.environment
  prevent_destroy      = var.prevent_destroy
  versioning_status    = var.versioning_status
  encryption_algorithm = var.encryption_algorithm
  enable_logging       = var.enable_logging
  log_target_bucket    = var.log_target_bucket
  log_target_prefix    = var.log_target_prefix
  prefixes             = var.prefixes
}

############################################
# 🐘 RDS Module
############################################
module "RDS" {
  source = "./modules/RDS"
  project_name  = var.project_name
  environment   = var.environment
  db_name           = var.db_name
  db_username       = var.db_username
  db_password       = var.db_password
  db_port           = var.db_port
  instance_class    = var.instance_class
  allocated_storage = var.allocated_storage
  storage_type      = var.storage_type
  private_subnet_ids = module.vpc.private_subnet_ids
  security_group_ids = [module.security_groups.rds_sg_id]
  family                     = var.family
  engine                     = var.engine
  engine_version             = var.engine_version
  backup_retention           = var.backup_retention
  multi_az                   = var.multi_az
  deletion_protection        = var.deletion_protection
  publicly_accessible        = var.publicly_accessible
  skip_final_snapshot        = var.skip_final_snapshot
  performance_insights_enabled = var.performance_insights_enabled
  db_iam_auth                = var.db_iam_auth
  monitoring_interval        = var.monitoring_interval
  parameters                 = var.parameters
}

