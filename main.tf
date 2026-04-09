provider "aws" {
  region = "us-west-2"
}

# --- ÉTAPE 1 : RÉSEAU ---

resource "aws_vpc" "capstone_vpc" {
  cidr_block           = "192.168.0.0/27"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = { Name = "capstone-vpc" }
}

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.capstone_vpc.id
  cidr_block              = "192.168.0.0/28"
  map_public_ip_on_launch = true
  availability_zone       = "us-west-2a"
  tags = { Name = "capstone-public-subnet" }
}

resource "aws_subnet" "private_subnet" {
  vpc_id            = aws_vpc.capstone_vpc.id
  cidr_block        = "192.168.0.16/28"
  availability_zone = "us-west-2a"
  tags = { Name = "capstone-private-subnet" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.capstone_vpc.id
  tags   = { Name = "capstone-igw" }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.capstone_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = { Name = "public-route-table" }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.capstone_vpc.id
  tags   = { Name = "private-route-table" }
}

resource "aws_route_table_association" "private_assoc" {
  subnet_id      = aws_subnet.private_subnet.id
  route_table_id = aws_route_table.private_rt.id
}

# --- ÉTAPE 2 : SÉCURITÉ ---

resource "aws_security_group" "wp_sg" {
  name   = "wordpress-sg"
  vpc_id = aws_vpc.capstone_vpc.id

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

resource "aws_security_group" "db_sg" {
  name   = "mysql-sg"
  vpc_id = aws_vpc.capstone_vpc.id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.wp_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# --- ÉTAPE 3 & 4 : INSTANCES & CONFIGURATION ---

resource "aws_instance" "wordpress_server" {
  ami           = "ami-0cf2b4e024cdb6960" # Amazon Linux 2023 us-west-2
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.wp_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install -y httpd mariadb105 php php-mysqlnd wget
              systemctl start httpd
              systemctl enable httpd
              cd /var/www/html
              wget https://wordpress.org/latest.tar.gz
              tar -xzf latest.tar.gz
              cp -r wordpress/* .
              chown -R apache:apache /var/www/html
              EOF

  tags = { Name = "Wordpress-Server" }
}

resource "aws_instance" "mysql_server" {
  ami           = "ami-0cf2b4e024cdb6960"
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.public_subnet.id # Placé en public selon votre consigne optionnelle
  vpc_security_group_ids = [aws_security_group.db_sg.id]

  tags = { Name = "MySQL-Server" }
}      