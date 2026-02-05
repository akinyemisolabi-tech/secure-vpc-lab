# Bastion Security Group - Allows SSH from internet
resource "aws_security_group" "akin_bastion_sg" {
  name        = "akin-bastion-sg"
  description = "Allow SSH from internet to Bastion"
  vpc_id      = aws_vpc.akin_vpc.id

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "akin-bastion-sg"
    Project = "akin-secure-vpc-project"
  }
}

# Private EC2 Security Group - Allows SSH only from Bastion
resource "aws_security_group" "akin_private_sg" {
  name        = "akin-private-sg"
  description = "Allow SSH only from Bastion"
  vpc_id      = aws_vpc.akin_vpc.id

  ingress {
    description     = "SSH from Bastion only"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.akin_bastion_sg.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "akin-private-sg"
    Project = "akin-secure-vpc-project"
  }
}
