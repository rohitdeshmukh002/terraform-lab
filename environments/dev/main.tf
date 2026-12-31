
terraform {
  required_version = ">= 1.5.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket       = "rohit-terraform-lab-state-034971967372"
    key          = "dev/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.aws_region
}

# --------------------------------
# IAM Role for EC2
# --------------------------------

resource "aws_iam_role" "dev_ec2_role" {
  name = "terraform-cicd-dev-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name        = "terraform-cicd-dev-ec2-role"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

# --------------------------------
# Attach SSM permissions
# --------------------------------

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role = aws_iam_role.dev_ec2_role.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# --------------------------------
# IAM Instance Profile
# --------------------------------

resource "aws_iam_instance_profile" "dev_server_profile" {
  name = "terraform-cicd-dev-instance-profile"

  role = aws_iam_role.dev_ec2_role.name
}

# --------------------------------
# EC2 Instance
# --------------------------------

resource "aws_instance" "dev_server" {
  ami           = var.ami_id
  instance_type = var.instance_type

  iam_instance_profile = aws_iam_instance_profile.dev_server_profile.name

  # Enable EBS optimization
  ebs_optimized = true

  # Enable detailed monitoring
  monitoring = true

  # Require IMDSv2
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  # Enable root EBS encryption
  root_block_device {
    encrypted = true
  }

  tags = {
    Name        = "terraform-cicd-dev"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}
