# Find Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

# Bastion Host - In public subnet (entry point)
resource "aws_instance" "akin_bastion" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.micro"
  key_name               = "ASAWSKeyPair"
  subnet_id              = aws_subnet.akin_public_subnet.id
  vpc_security_group_ids = [aws_security_group.akin_bastion_sg.id]

  # FIXED: Encrypt root volume
  root_block_device {
    encrypted   = true
    volume_type = "gp3"
  }

  # FIXED: Require IMDSv2 (prevents SSRF attacks)
  metadata_options {
    http_tokens   = "required"
    http_endpoint = "enabled"
  }

  tags = {
    Name    = "akin-bastion"
    Project = "akin-secure-vpc-project"
  }
}

# Private EC2 - In private subnet (no public IP)
resource "aws_instance" "akin_private_ec2" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.micro"
  key_name               = "ASAWSKeyPair"
  subnet_id              = aws_subnet.akin_private_subnet.id
  vpc_security_group_ids = [aws_security_group.akin_private_sg.id]

  # FIXED: Encrypt root volume
  root_block_device {
    encrypted   = true
    volume_type = "gp3"
  }

  # FIXED: Require IMDSv2 (prevents SSRF attacks)
  metadata_options {
    http_tokens   = "required"
    http_endpoint = "enabled"
  }

  tags = {
    Name    = "akin-private-ec2"
    Project = "akin-secure-vpc-project"
  }
}
