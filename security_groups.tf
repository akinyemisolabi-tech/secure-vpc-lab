# Bastion Security Group - Allows SSH from specific IP only
resource "aws_security_group" "akin_bastion_sg" {
  name        = "akin-bastion-sg"
  description = "Allow SSH from trusted IP to Bastion"
  vpc_id      = aws_vpc.akin_vpc.id

  # FIXED: Restricted to your IP only (was 0.0.0.0/0)
  ingress {
    description = "SSH from trusted IP only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["76.67.4.87/32"]
  }

  # FIXED: Restrict egress to necessary traffic only
  egress {
    description = "SSH to private subnet"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.2.0/24"]
  }

  egress {
    description = "HTTPS for package updates"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTP for package updates"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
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

  # FIXED: Restrict egress to necessary traffic only
  egress {
    description = "HTTPS for package updates"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTP for package updates"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "akin-private-sg"
    Project = "akin-secure-vpc-project"
  }
}
