# 📘 Infrastructure

## 🏗 Overview

This directory "Infrastructure/" contains the complete Infrastructure as Code (IaC) setup for
provisioning and managing the cloud environment that powers the Automated ERPNext Deployment.
The project follows a modular architecture, making each component reusable, maintainable, and
cost-efficient — ideal for both demo and production-ready environments.

---

## 📂 Folder Layout

```bash
Infrastructure/
├── main.tf                # Root orchestrator — integrates all infrastructure modules
├── variables.tf           # Centralized variable definitions for flexibility
├── outputs.tf             # Key resource outputs for external references
├── terraform.tfvars       # Environment-specific configuration values
├── modules/               # Collection of reusable infrastructure modules
│   ├── vpc/               # Networking layer (VPC, subnets, routing)
│   ├── security/          # Security Groups and access rules
│   ├── iam/               # IAM roles, policies, and permissions
│   ├── bastion/           # Bastion host for secure administrative access
│   ├── alb/               # Application Load Balancer configuration
│   ├── s3/                # S3 bucket for storage or backend state
│   ├── rds/               # RDS database instance configuration
│   ├──  eks/              # Amazon EKS cluster setup (if enabled)
│   └── README.md          # Documentation explaining what each module is for  
└── README.md              # Documentation explaining architecture and usage
```

## 🔗 Infrastructure Dependency Flow

```bash
                 ┌─────────────────────────┐
                 │        VPC Module       │
                 │  (Subnets, Routing, IGW)│
                 └───────────┬─────────────┘
                             │
                             ▼
                 ┌─────────────────────────┐
                 │    Security Module      │
                 │ (Security Groups, NACLs)│
                 └───────────┬─────────────┘
                             │
       ┌─────────────────────┼─────────────────────┐
       ▼                     ▼                     ▼
┌─────────────┐      ┌──────────────┐      ┌────────────────┐
│   IAM       │      │    RDS       │      │      EKS       │
│ (Roles &    │      │ (PostgreSQL) │      │ (K8s Cluster)  │
│  Policies)  │      └──────┬───────┘      └──────┬─────────┘
└─────────────┘             │                   │
                            ▼                   ▼
                     ┌──────────────┐     ┌──────────────┐
                     │     ALB      │     │   Bastion    │
                     │ (Public Load │     │ (Admin Access│
                     │  Balancer)   │     │   via SSH/SSM)│
                     └──────────────┘     └──────────────┘
```

## **🧠 Interpretation**

- VPC is the foundational layer — every resource lives within it.
- Security defines communication boundaries between all components.
- IAM provides the necessary roles and permissions for automation and control.
- RDS and EKS operate within private subnets for secure workloads.
- ALB routes external traffic to workloads running in EKS or EC2 app nodes.
- Bastion enables restricted administrative access into the private network.

---

## ⚙️ main.tf

The `main.tf` file is the **heart of the infrastructure**.  
It defines how different modules interact and share data.

### 🔑 Key Responsibilities

- **Module Calls:** Imports and configures:
  - `vpc` – Networking setup (VPC, subnets, route tables, etc.)
  - `security` – Security groups and access rules
  - `iam` – Roles, policies, and EC2 permissions
  - `bastion` – EC2 Bastion Host setup
  - `alb`, `s3`, `rds`, and `eks` – For load balancing, storage, database, and Kubernetes resources

- **Data Flow:** Passes outputs from one module (e.g., VPC subnets) into another (e.g., Bastion Host).

- **Dependencies:** Ensures proper order of resource creation (e.g., Security Groups before EC2).

### 💡 Example Snippet

```hcl
module "bastion" {
  source            = "./modules/bastion"
  ami_id            = var.bastion_ami
  instance_type     = var.bastion_instance_type
  subnet_id         = module.vpc.public_subnet_id
  security_group_id = module.security.bastion_sg_id
  key_name          = var.key_name
  enable_eip        = true
}
```

## 🧩 variables.tf

Defines input variables that control how modules behave.
Each variable can be customized in terraform.tfvars or via CLI flags.

### Example Variables

```hcl
variable "region" {
  description = "AWS region where infrastructure is deployed"
  type        = string
  default     = "us-east-1"
}

variable "key_name" {
  description = "Key pair name for Bastion Host SSH access"
  type        = string
}

variable "admin_cidr_blocks" {
  description = "List of IPs allowed SSH access to Bastion Host"
  type        = list(string)
}
```

### Purpose

- Promotes reusability and flexibility
- Keeps secrets or environment-specific details out of code
- Enables multi-environment deployment (dev, staging, prod)

## 📤 outputs.tf

Defines exported values from your root module that may be needed later (e.g., in CI/CD pipelines or monitoring).

### Example Outputs

```hcl
output "bastion_public_ip" {
  description = "The Elastic IP address of the Bastion Host"
  value       = module.bastion.bastion_public_ip
}

output "vpc_id" {
  description = "ID of the created VPC"
  value       = module.vpc.vpc_id
}
```

### Purpose

- Makes important resource details accessible
- Helps integrate with pipelines or observability tools
- Simplifies debugging and connectivity checks

## 🧾 terraform.tfvars

Stores the actual values for variables defined in variables.tf.
This is the environment-specific configuration file.

### Example

```hcl
region                = "us-east-1"
key_name              = "cloudvisionary-keypair"
admin_cidr_blocks     = ["203.0.113.10/32"]
bastion_ami           = "ami-0c55b159cbfafe1f0"
bastion_instance_type = "t3.micro"
environment           = "demo"
project_name          = "cloudvisionary"
```

### Purpose

- Keeps sensitive or environment-specific data separate from code
- Supports multiple environment deployments (terraform.tfvars.dev, terraform.tfvars.prod)

## 🚀 Deployment Steps

### 1️⃣ **Initialize Terraform**

```bash
terraform init
```

Downloads provider plugins and initializes all modules.

### 2️⃣ **Validate Configuration**

```bash
terraform validate
```

Ensures syntax and variable definitions are correct.

### 3️⃣ **Preview Changes**

```bash
terraform plan -var-file="terraform.tfvars"
```

Shows what resources will be created or modified.

### 4️⃣ **Apply Configuration**

```bash
terraform apply -var-file="terraform.tfvars"
```

Deploys the infrastructure on AWS.

### 5️⃣ **Destroy Infrastructure**

```bash
terraform destroy -var-file="terraform.tfvars"
```

Tears down everything (including EIP and Bastion Host).

## ⚠️ Demo Environment Note

Since this is a demo project, AWS costs can accumulate if resources are left running.
After testing:

```bash
terraform destroy -var-file="terraform.tfvars"
```

If you ever want to protect critical resources, set:

```bash
lifecycle {
  prevent_destroy = true
}
```

## 📦 Optional: Backend Setup

When ready to manage remote Terraform state, you can enable the backend configuration (backend-bootstrap) to create:

- An S3 bucket for Terraform state storage
- A DynamoDB table for state locking

This ensures team collaboration and state consistency across environments.

## 🧠 Notes

- Outputs will display essential details (like the Bastion Host’s IP) after deployment.
- Ensure your IAM permissions allow managing:

  - EC2
  - IAM
  - VPC
  - SSM
  - Elastic IPs

## ✅ Summary

This root configuration ties together all modular components of your infrastructure — making it reusable, secure, and environment-agnostic.
It’s the control center for deploying, managing, and destroying your full stack with minimal manual effort.

-💡 Designed and orchestrated by Hamed Ayojide — Cloud Visionary.
