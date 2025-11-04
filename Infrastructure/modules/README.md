# Modules Overview

This directory contains all the reusable **infrastructure modules** that together define the complete AWS environment.  
Each module is designed to be independent, composable, and maintainable — following Infrastructure as Code (IaC) best practices.

---

## 🏗️ Module Architecture

The modules work together to create a secure, scalable cloud environment for deploying workloads like EKS clusters, RDS databases, and application services

```bash
modules/
├── vpc/
│ ├── main.tf
│ ├── variables.tf
│ └── outputs.tf
├── security/
│ ├── main.tf
│ ├── variables.tf
│ └── outputs.tf
├── iam/
│ ├── main.tf
│ ├── variables.tf
│ └── outputs.tf
├── eks/
│ ├── main.tf
│ ├── variables.tf
│ └── outputs.tf
├── rds/
│ ├── main.tf
│ ├── variables.tf
│ └── outputs.tf
├── alb/
│ ├── main.tf
│ ├── variables.tf
│ └── outputs.tf
├── bastion/
│ ├── main.tf
│ ├── variables.tf
│ └── outputs.tf
└── README.md
```

## 🧩 Module Summaries

### 1. 🕸️ **VPC Module**

Creates the base networking layer — **VPC**, **public/private subnets**, **route tables**, and **Internet Gateway**.  
All other modules depend on the VPC outputs for networking.

**Key Outputs:**

- VPC ID  
- Public & Private Subnet IDs  
- Route Table IDs  

---

### 2. 🔒 **Security Module**

Defines and manages all **Security Groups** used across the infrastructure:

- EKS Cluster and Worker Nodes  
- RDS Database  
- ALB (Application Load Balancer)  
- Bastion Host

Implements least-privilege access between components (e.g., ALB → App, App → DB).

**Dependencies:**  
Uses VPC ID from the VPC module.

---

### 3. 👤 **IAM Module**

Creates **IAM roles and policies** required by the infrastructure:

- EKS Cluster Role  
- Node Group Role  
- Bastion/Admin Role  
- Optional RDS Access Policy  

**Outputs:**  

- IAM Role ARNs for EKS, Node Group, and Bastion  
- Policy Attachments  

---

### 4. ☸️ **EKS Module**

Deploys the **Amazon Elastic Kubernetes Service (EKS)** cluster.  
Includes:

- Control Plane  
- Managed Node Group  
- IAM & Networking integration  

**Dependencies:**  

- VPC (for subnets)  
- IAM (for roles)  
- Security (for SGs)

**Outputs:**  

- Cluster Name  
- Cluster Endpoint  
- Kubeconfig Data  

---

### 5. 🧱 **RDS Module**

Creates an **Amazon RDS** instance (PostgreSQL/MySQL).  
Includes:

- DB Subnet Group  
- Security Group access  
- Optional encryption & backup retention  

**Dependencies:** 

- VPC (for subnets)  
- Security (for DB SG)  

**Outputs:**  

- RDS Endpoint  
- DB Identifier  

---

### 6. 🌐 **ALB Module**

Creates an **Application Load Balancer (ALB)** for routing external traffic to workloads like EKS or web apps.

Includes:

- ALB, Target Group, and Listener configuration  
- Health checks and routing setup  

**Dependencies:**  

- VPC for networking  
- Security for ALB SG  

**Outputs:**  

- ALB DNS Name  
- Target Group ARNs  

---

### 7. ☁️ **S3 Module**

Provisions **S3 buckets** for application assets, logs, or demo Terraform state storage.

Includes:

- Versioning, encryption, and optional logging  
- Lightweight setup for demo/testing environments  

**Outputs:**

- S3 Bucket Name  
- S3 Bucket ARN  

---

### 8. 🖥️ **Bastion Module**

Deploys a **Bastion EC2 instance** for secure administrative access to private subnets.  
Supports:

- Optional Elastic IP allocation  
- SSM Parameter Store for persistence  
- Secure access via SSH or SSM Session Manager  

> 💡 The Bastion module is optional. For production setups, consider using **AWS SSM Session Manager** instead of SSH.

**Dependencies:**  

- VPC for subnet placement  
- Security for Bastion SG  
- IAM for role attachment  

**Outputs:**  

- Instance ID  
- Public & Private IPs  

---

## 🔗 Module Dependency Graph

```bash
      +-----------+
      |   VPC     |
      +-----+-----+
            |
            v
      +-----------+
      | Security  |
      +-----+-----+
            |
  +---------+----------+
  |         |          |
  v         v          v
+-----+   +------+   +--------+
| IAM |   | EKS  |   |  RDS   |
+--+--+   +--+---+   +----+---+
   |         |            |
   v         v            v
   +-----+   +------+   +--------+
   | ALB |   | Bastion |   |  S3   |
   +-----+   +------+   +--------+
```

## 🧠 Design Principles

- Reusable: Each module can be used independently or combined with others.

- Composable: Designed with clear input/output variables for chaining.

- Secure: Uses least privilege access, isolated subnets, and controlled SGs.

- Scalable: Built for multi-environment and multi-AZ deployments.

- Automatable: CI/CD friendly for provisioning and updates.

## 🧰 Requirements

- Terraform v1.6+
- AWS CLI v2+
- kubectl v1.25+
- Helm v3+

## 🧩 Example Module Usage (from root main.tf)

```hcl
module "vpc" {
  source = "./modules/vpc"
  project_name = var.project_name
  environment  = var.environment
}

module "security" {
  source = "./modules/security"
  vpc_id = module.vpc.vpc_id
  project_name = var.project_name
  environment  = var.environment
}

module "eks" {
  source = "./modules/eks"
  vpc_id = module.vpc.vpc_id
  security_group_ids = [module.security.eks_sg_id]
  project_name = var.project_name
  environment  = var.environment
}

module "rds" {
  source = "./modules/rds"
  vpc_id = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  security_group_ids = [module.security.rds_sg_id]
  project_name = var.project_name
  environment  = var.environment
}

module "alb" {
  source = "./modules/alb"
  vpc_id = module.vpc.vpc_id
  subnet_ids = module.vpc.public_subnet_ids
  security_group_ids = [module.security.alb_sg_id]
  project_name = var.project_name
  environment  = var.environment
}

module "bastion" {
  source = "./modules/bastion"
  subnet_id = module.vpc.public_subnet_ids[0]
  security_group_id = module.security.bastion_sg_id
  vpc_id = module.vpc.vpc_id
  project_name = var.project_name
  environment  = var.environment
}
```

## 🧱 Future Enhancements

🧱 Backend Bootstrap Module

For production environments, consider using an S3 + DynamoDB backend to securely store and lock Terraform state.
This demo setup uses local state for simplicity.

## 👨‍💻 Maintainer

Hamed Ayojide — Cloud Visionary
Building scalable, secure, and purposeful cloud systems.
