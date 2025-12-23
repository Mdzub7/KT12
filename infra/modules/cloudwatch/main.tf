########################
# CloudWatch settings  #
########################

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
variable "lambda_function_name" { type = string }
variable "retention_days" { type = number default = 14 }

locals {
  tags = {
    Project = var.project
    Managed = "terraform"
  }
}

resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.lambda_function_name}"
  retention_in_days = var.retention_days
  tags              = local.tags
}

output "log_group_name" {
  value       = aws_cloudwatch_log_group.lambda.name
  description = "Lambda log group name"
}

