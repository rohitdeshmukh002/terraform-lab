
terraform {
  required_version = ">= 1.5.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "aws_instance" "dev_server" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name        = "terraform-cicd-dev"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}
