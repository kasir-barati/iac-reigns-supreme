terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "iac-reigns-supreme" # change it to your github repo name or your desired project name.
      ManagedBy   = "terraform"
      Stack       = "bootstrap"
      Environment = "shared"
    }
  }
}
