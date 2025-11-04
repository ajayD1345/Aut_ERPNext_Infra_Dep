##########################################
# Bastion Host — Secure Entry Point
##########################################

resource "aws_instance" "bastion" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [var.security_group_id]
  key_name                    = var.key_name
  associate_public_ip_address = false  # We use an Elastic IP instead

  tags = {
    Name        = "${var.project_name}-bastion"
    Environment = var.environment
  }
}

# Allocate and attach Elastic IP for persistent SSH access
resource "aws_eip" "bastion_eip" {
  instance = aws_instance.bastion.id
  domain   = "vpc"

  tags = {
    Name        = "${var.project_name}-bastion-eip"
    Environment = var.environment
  }
}

# Optional: Store Bastion’s public IP in SSM for automation
resource "aws_ssm_parameter" "bastion_ip_param" {
  name  = "/${var.project_name}/${var.environment}/bastion/public_ip"
  type  = "String"
  value = aws_eip.bastion_eip.public_ip
  tags = {
    Environment = var.environment
  }
}
