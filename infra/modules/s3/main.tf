######################
# S3 data buckets     #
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

variable "project" {
  description = "Project identifier used for naming"
  type        = string
}

variable "region" {
  description = "AWS region for data bucket"
  type        = string
  default     = "ap-south-1"
}

variable "data_bucket_name" {
  description = "Name of the S3 bucket for pipeline data"
  type        = string
}

variable "input_prefix" {
  description = "Input folder prefix"
  type        = string
}

variable "output_prefix" {
  description = "Output folder prefix"
  type        = string
}

variable "use_kms" {
  description = "Whether to use KMS for encryption"
  type        = bool
  default     = false
}

variable "kms_key_arn" {
  description = "KMS key ARN for bucket encryption when use_kms is true"
  type        = string
  default     = ""
}

locals {
  tags = {
    Project = var.project
    Managed = "terraform"
  }
}

resource "aws_s3_bucket" "data" {
  bucket = var.data_bucket_name
  tags   = local.tags
}

resource "aws_s3_bucket_public_access_block" "data" {
  bucket                  = aws_s3_bucket.data.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "data" {
  bucket = aws_s3_bucket.data.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "data" {
  bucket = aws_s3_bucket.data.id
  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = var.use_kms ? var.kms_key_arn : null
      sse_algorithm     = var.use_kms ? "aws:kms" : "AES256"
    }
  }
}

resource "aws_s3_bucket" "athena_results" {
  bucket = "${var.project}-athena-results-${var.region}"
  tags   = local.tags
}

resource "aws_s3_bucket_public_access_block" "athena_results" {
  bucket                  = aws_s3_bucket.athena_results.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "data_bucket_arn" {
  value       = aws_s3_bucket.data.arn
  description = "ARN of data bucket"
}

output "athena_results_bucket" {
  value       = aws_s3_bucket.athena_results.bucket
  description = "Name of Athena results bucket"
}

