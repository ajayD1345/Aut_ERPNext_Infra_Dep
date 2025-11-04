output "bastion_public_ip" {
  description = "Elastic IP of the Bastion host"
  value       = aws_eip.bastion_eip.public_ip
}

output "bastion_instance_id" {
  description = "Instance ID of the Bastion host"
  value       = aws_instance.bastion.id
}
