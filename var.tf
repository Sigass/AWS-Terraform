variable "region" {
  description = "La région AWS pour le projet"
  type        = string
  default     = "us-west-2"
}

variable "vpc_cidr" {
  description = "Bloc CIDR pour le VPC"
  type        = string
}

variable "public_subnet_cidr" {
  type = string
}

variable "private_subnet_cidr" {
  type = string
}