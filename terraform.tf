terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0" # Utilise la version 5 la plus stable
    }
  }
}

provider "aws" {
  region = var.region
}