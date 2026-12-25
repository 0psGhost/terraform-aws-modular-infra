terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "<your-aws-region>"
  default_tags {
    tags = {
      Environment = var.environment
      Application = var.project_name
      ManagedBy   = "Terraform"
    }
  }
}

