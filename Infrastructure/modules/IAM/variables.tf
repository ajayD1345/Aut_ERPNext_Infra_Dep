##########################################
# VARIABLES — IAM Module
##########################################

# Project and environment naming
variable "project_name" {}
variable "environment" {}

# S3 bucket name for logs/backups
variable "s3_bucket_name" {}

# Common tags for all IAM resources
variable "tags" {}
