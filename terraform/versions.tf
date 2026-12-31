terraform {
  required_version = "1.17.3"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }

  # bucket と region は -backend-config=backend.hcl で渡す
  backend "s3" {
    key          = "security-notify/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.region

  # このproviderで作る全リソースに付くタグ
  default_tags {
    tags = {
      Project    = var.name_prefix
      ManagedBy  = "terraform"
      Repository = "aws-security-notify"
    }
  }
}

data "aws_caller_identity" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id
}
