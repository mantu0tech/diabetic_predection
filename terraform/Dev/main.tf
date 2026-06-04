terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.0" }
  }
  backend "s3" {
    bucket  = "diabetes-mlops-tfstate-dev"   # create this S3 bucket first
    key     = "dev/terraform.tfstate-dev"
    region  = "us-east-1"
    profile = "dev"
  }
}

provider "aws" {
  region  = "us-east-1"
  profile = "dev"
}

variable "prod_account_id" {
  description = "Account 2 production account ID"
  default     = "051826716700"   # replace with your real prod account ID
}