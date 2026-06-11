terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# 1. Custom VPC එකක් නිර්මාණය කිරීම
resource "aws_vpc" "custom_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "DevOps-Project3-VPC"
  }
}

# 2. VPC එක ඇතුළේ Public Subnet එකක් සෑදීම
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.custom_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true # මේ subnet එකේ හැදෙන සර්වර්ස් වලට ඔටෝ Public IP එකක් දීමට

  tags = {
    Name = "Project3-Public-Subnet"
  }
}

# 3. අන්තර්ජාලය සමඟ සම්බන්ධ වීමට Internet Gateway එකක් සෑදීම
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.custom_vpc.id

  tags = {
    Name = "Project3-Internet-Gateway"
  }
}

# 4. Route Table එකක් සාදා එය Internet Gateway එකට සම්බන්ධ කිරීම (Routing)
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.custom_vpc.id

  route {
    cidr_block = "0.0.0.0/0" # ඕනෑම තැනක සිට එන Traffic
    gateway_id = aws_internet_gateway.igw.id # Internet Gateway එක හරහා යැවීමට
  }

  tags = {
    Name = "Project3-Public-RouteTable"
  }
}

# 5. Route Table එක Subnet එකට සම්බන්ධ කිරීම (Association)
resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# 6. අපේ අලුත් VPC එකට ගැළපෙන Security Group එකක් සෑදීම
resource "aws_security_group" "custom_sg" {
  name        = "custom-vpc-sg"
  description = "Allow HTTP and SSH inside custom VPC"
  vpc_id      = aws_vpc.custom_vpc.id # අපේ නව VPC ID එක මෙතනට සම්බන්ධ කර ඇත

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 7. අපේම Custom Subnet එක ඇතුළත EC2 Server එක නිර්මාණය කිරීම
resource "aws_instance" "custom_network_server" {
  ami                    = "ami-0c7217cdde317cfec" # Ubuntu 22.04 LTS
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public_subnet.id # අපේ නව Subnet එක
  vpc_security_group_ids = [aws_security_group.custom_sg.id]

associate_public_ip_address = true

  user_data = <<-EOF
              #!/bin/bash
              sudo apt-get update -y
              sudo apt-get install nginx -y
              sudo systemctl start nginx
              sudo systemctl enable nginx
              echo "<h1>Welcome to DevOps Project 3! Dynamic Networking inside a Custom AWS VPC 🌐🚀</h1>" | sudo tee /var/www/html/index.html
              EOF

  tags = {
    Name = "DevOps-Project3-CustomVPC-Server"
  }
}