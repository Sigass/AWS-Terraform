output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.capstone_vpc.id
}

output "public_subnet_id" {
  description = "The ID of the public subnet"
  value       = aws_subnet.public_subnet.id
}

output "private_subnet_id" {
  description = "The ID of the private subnet"
  value       = aws_subnet.private_subnet.id
}

output "wordpress_security_group_id" {
  description = "The ID of the WordPress security group"
  value       = aws_security_group.wp_sg.id
}

output "mysql_security_group_id" {
  description = "The ID of the MySQL security group"
  value       = aws_security_group.db_sg.id
}

output "wordpress_instance_id" {
  description = "The ID of the WordPress EC2 instance"
  value       = aws_instance.wordpress_server.id
}

output "mysql_instance_id" {
  description = "The ID of the MySQL EC2 instance"
  value       = aws_instance.mysql_server.id
}
