######################
# Athena workgroup
######################

terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "project" { type = string }
variable "region"  { type = string  default = "ap-south-1" }
variable "workgroup_name" { type = string  default = "kt12-wg" }
variable "results_bucket" { type = string }

locals {
  tags = {
    Project = var.project
    Managed = "terraform"
  }
}

resource "aws_athena_workgroup" "wg" {
  name = var.workgroup_name
  configuration {
    enforce_workgroup_configuration = true
    result_configuration {
      output_location = "s3://${var.results_bucket}/results/"
    }
  }
  tags = local.tags
}

output "workgroup_name" {
  value       = aws_athena_workgroup.wg.name
  description = "Athena workgroup name"
}

