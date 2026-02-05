# Bastion Public IP
output "bastion_public_ip" {
  description = "Public IP of Bastion Host"
  value       = aws_instance.akin_bastion.public_ip
}

# Private EC2 Private IP
output "private_ec2_private_ip" {
  description = "Private IP of Private EC2"
  value       = aws_instance.akin_private_ec2.private_ip
}

# SSH Command to Bastion
output "ssh_to_bastion" {
  description = "SSH command to connect to Bastion"
  value       = "ssh -i ~/Downloads/ASAWSKeyPair.pem ec2-user@${aws_instance.akin_bastion.public_ip}"
}

# SSH Command from Bastion to Private EC2
output "ssh_to_private_from_bastion" {
  description = "Run this command AFTER you SSH into Bastion"
  value       = "ssh -i ASAWSKeyPair.pem ec2-user@${aws_instance.akin_private_ec2.private_ip}"
}
