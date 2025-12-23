######################
# Lambda function    #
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
variable "lambda_role_arn" { type = string }
variable "function_name" { type = string }
variable "artifact_path" { type = string }
variable "handler" { type = string  default = "handler.lambda_handler" }
variable "runtime" { type = string  default = "python3.9" }
variable "timeout" { type = number  default = 30 }
variable "memory_size" { type = number  default = 512 }
variable "bucket_name" { type = string }
variable "input_prefix" { type = string }
variable "output_prefix" { type = string }
variable "data_wrangler_layer_arn" { type = string  default = "" }

locals {
  tags = {
    Project = var.project
    Managed = "terraform"
  }
}

resource "aws_lambda_function" "merge" {
  function_name = var.function_name
  role          = var.lambda_role_arn
  filename      = var.artifact_path
  handler       = var.handler
  runtime       = var.runtime
  timeout       = var.timeout
  memory_size   = var.memory_size

  source_code_hash = filebase64sha256(var.artifact_path)

  environment {
    variables = {
      BUCKET        = var.bucket_name
      INPUT_PREFIX  = var.input_prefix
      OUTPUT_PREFIX = var.output_prefix
    }
  }

  dynamic "layers" {
    for_each = var.data_wrangler_layer_arn != "" ? [var.data_wrangler_layer_arn] : []
    content  = layers.value
  }

  tags = local.tags
}

resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${aws_lambda_function.merge.function_name}"
  retention_in_days = var.log_retention_days
  tags              = local.tags
}

variable "log_retention_days" {
  type        = number
  description = "CloudWatch log retention days"
  default     = 14
}

output "lambda_function_arn" {
  value       = aws_lambda_function.merge.arn
  description = "ARN of the Lambda function"
}

