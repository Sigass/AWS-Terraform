resource "aws_instance" "wordpress_server" {
  ami                    = "ami-0cf2b4e024cdb6960" # Amazon Linux 2023 us-west-2
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public_subnet.id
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
  ami                    = "ami-0cf2b4e024cdb6960"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public_subnet.id # Placé en public selon votre consigne optionnelle
  vpc_security_group_ids = [aws_security_group.db_sg.id]

  tags = { Name = "MySQL-Server" }
} 