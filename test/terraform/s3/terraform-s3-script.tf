terraform {
  # Exact pin: the Humanitec driver runs this without a lock file. HashiCorp release keys
  # leaked on 2026-12-05, so only adopt provider releases after verifying them.
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.100.0"
    }
  }
}

variable "REGION" {
  type = string
}

variable "BUCKET" {
  type = string
}


variable "ACCESS_KEY" {
  type = object({
    ID    = string
    VALUE = string
  })
  sensitive = true
}

provider "aws" {
  region     = var.REGION
  access_key = var.ACCESS_KEY.ID
  secret_key = var.ACCESS_KEY.VALUE
  default_tags {
    tags = {
      Humanitec = true
    }
  }
}

module "aws_s3" {
  source = "terraform-aws-modules/s3-bucket/aws"

  bucket                   = var.BUCKET
  acl                      = "private"
  force_destroy            = true
  control_object_ownership = true
  object_ownership         = "BucketOwnerPreferred"
  version                  = "4.11.0"
}

output "region" {
  value = module.aws_s3.s3_bucket_region
}

output "bucket" {
  value = module.aws_s3.s3_bucket_id
}

output "aws_access_key_id" {
  value     = var.ACCESS_KEY.ID
  sensitive = true
}

output "aws_secret_access_key" {
  value     = var.ACCESS_KEY.VALUE
  sensitive = true
}
