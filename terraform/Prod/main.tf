terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.0" }
  }
  backend "s3" {
    bucket  = "diabetes-mlops-tfstate-prod"
    key     = "prod/terraform.tfstate"
    region  = "us-east-1"
    profile = "prod"
  }
}

provider "aws" {
  region  = "us-east-1"
  profile = "prod"
}

variable "dev_account_id"  { default = "324352301517" }
variable "image_tag"       { default = "latest" }
variable "repo"  { default = "324352301517.dkr.ecr.us-east-1.amazonaws.com/ml" }