# VPC - My private network
resource "aws_vpc" "akin_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name    = "akin-vpc"
    Project = "akin-secure-vpc-project"
  }
}

# Internet Gateway - Door to the internet
resource "aws_internet_gateway" "akin_igw" {
  vpc_id = aws_vpc.akin_vpc.id

  tags = {
    Name    = "akin-igw"
    Project = "akin-secure-vpc-project"
  }
}

# Public Subnet - Where Bastion Host will live
resource "aws_subnet" "akin_public_subnet" {
  vpc_id                  = aws_vpc.akin_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name    = "akin-public-subnet"
    Project = "akin-secure-vpc-project"
  }
}

# Private Subnet - Where Private EC2 will live (no public IP)
resource "aws_subnet" "akin_private_subnet" {
  vpc_id                  = aws_vpc.akin_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = false

  tags = {
    Name    = "akin-private-subnet"
    Project = "akin-secure-vpc-project"
  }
}

# Elastic IP for NAT Gateway
resource "aws_eip" "akin_nat_eip" {
  domain = "vpc"

  tags = {
    Name    = "akin-nat-eip"
    Project = "akin-secure-vpc-project"
  }
}

# NAT Gateway - Lets private subnet reach internet (outbound only)
resource "aws_nat_gateway" "akin_nat_gateway" {
  allocation_id = aws_eip.akin_nat_eip.id
  subnet_id     = aws_subnet.akin_public_subnet.id

  tags = {
    Name    = "akin-nat-gateway"
    Project = "akin-secure-vpc-project"
  }

  depends_on = [aws_internet_gateway.akin_igw]
}

# Public Route Table - Routes traffic to Internet Gateway
resource "aws_route_table" "akin_public_route_table" {
  vpc_id = aws_vpc.akin_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.akin_igw.id
  }

  tags = {
    Name    = "akin-public-route-table"
    Project = "akin-secure-vpc-project"
  }
}

# Private Route Table - Routes traffic to NAT Gateway
resource "aws_route_table" "akin_private_route_table" {
  vpc_id = aws_vpc.akin_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.akin_nat_gateway.id
  }

  tags = {
    Name    = "akin-private-route-table"
    Project = "akin-secure-vpc-project"
  }
}

# Associate Public Route Table with Public Subnet
resource "aws_route_table_association" "akin_public_rta" {
  subnet_id      = aws_subnet.akin_public_subnet.id
  route_table_id = aws_route_table.akin_public_route_table.id
}

# Associate Private Route Table with Private Subnet
resource "aws_route_table_association" "akin_private_rta" {
  subnet_id      = aws_subnet.akin_private_subnet.id
  route_table_id = aws_route_table.akin_private_route_table.id
}

# FIXED: Add VPC Flow Logs for network visibility

# IAM Role for VPC Flow Logs
resource "aws_iam_role" "akin_flow_logs_role" {
  name = "akin-vpc-flow-logs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name    = "akin-flow-logs-role"
    Project = "akin-secure-vpc-project"
  }
}

# IAM Policy for Flow Logs to write to CloudWatch
resource "aws_iam_role_policy" "akin_flow_logs_policy" {
  name = "akin-vpc-flow-logs-policy"
  role = aws_iam_role.akin_flow_logs_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# CloudWatch Log Group to store flow logs
resource "aws_cloudwatch_log_group" "akin_flow_logs" {
  name              = "/aws/vpc/akin-vpc-flow-logs"
  retention_in_days = 30

  tags = {
    Name    = "akin-vpc-flow-logs"
    Project = "akin-secure-vpc-project"
  }
}

# VPC Flow Logs - Captures all network traffic
resource "aws_flow_log" "akin_vpc_flow_log" {
  vpc_id               = aws_vpc.akin_vpc.id
  traffic_type         = "ALL"
  log_destination_type = "cloud-watch-logs"
  log_destination      = aws_cloudwatch_log_group.akin_flow_logs.arn
  iam_role_arn         = aws_iam_role.akin_flow_logs_role.arn

  tags = {
    Name    = "akin-vpc-flow-log"
    Project = "akin-secure-vpc-project"
  }
}
