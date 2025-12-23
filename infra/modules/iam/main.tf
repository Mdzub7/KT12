######################
# IAM roles 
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
variable "data_bucket_name" { type = string }
variable "input_prefix" { type = string }
variable "output_prefix" { type = string }

locals {
  tags = {
    Project = var.project
    Managed = "terraform"
  }
}

data "aws_iam_policy_document" "lambda_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "lambda" {
  name               = "${var.project}-lambda-exec"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
  tags               = local.tags
}

data "aws_iam_policy_document" "lambda_s3_logs" {
  statement {
    sid     = "CloudWatchLogs"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = ["*"]
  }

  statement {
    sid     = "S3InputRead"
    actions = ["s3:GetObject"]
    resources = ["arn:aws:s3:::${var.data_bucket_name}/${var.input_prefix}/*"]
  }

  statement {
    sid     = "S3OutputWrite"
    actions = ["s3:PutObject"]
    resources = ["arn:aws:s3:::${var.data_bucket_name}/${var.output_prefix}/*"]
  }

  statement {
    sid     = "ListBucketLimited"
    actions = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::${var.data_bucket_name}"]
    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = [
        "${var.input_prefix}/*",
        "${var.output_prefix}/*"
      ]
    }
  }
}

resource "aws_iam_policy" "lambda_inline" {
  name   = "${var.project}-lambda-s3-logs"
  policy = data.aws_iam_policy_document.lambda_s3_logs.json
}

resource "aws_iam_role_policy_attachment" "lambda_attach" {
  role       = aws_iam_role.lambda.name
  policy_arn = aws_iam_policy.lambda_inline.arn
}

data "aws_iam_policy_document" "glue_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["glue.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "glue" {
  name               = "${var.project}-glue-crawler"
  assume_role_policy = data.aws_iam_policy_document.glue_assume.json
  tags               = local.tags
}

data "aws_iam_policy_document" "glue_s3_catalog" {
  statement {
    sid     = "S3OutputRead"
    actions = ["s3:GetObject"]
    resources = ["arn:aws:s3:::${var.data_bucket_name}/${var.output_prefix}/*"]
  }

  statement {
    sid     = "ListBucketOutput"
    actions = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::${var.data_bucket_name}"]
    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["${var.output_prefix}/*"]
    }
  }

  statement {
    sid = "GlueCatalogMinimal"
    actions = [
      "glue:GetDatabase",
      "glue:GetDatabases",
      "glue:CreateTable",
      "glue:UpdateTable",
      "glue:GetTable",
      "glue:GetTables",
      "glue:CreatePartition",
      "glue:UpdatePartition",
      "glue:GetPartition",
      "glue:GetPartitions"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "glue_inline" {
  name   = "${var.project}-glue-catalog-s3"
  policy = data.aws_iam_policy_document.glue_s3_catalog.json
}

resource "aws_iam_role_policy_attachment" "glue_attach_inline" {
  role       = aws_iam_role.glue.name
  policy_arn = aws_iam_policy.glue_inline.arn
}

resource "aws_iam_role_policy_attachment" "glue_attach_managed" {
  role       = aws_iam_role.glue.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

output "lambda_role_arn" {
  value       = aws_iam_role.lambda.arn
  description = "Lambda execution role ARN"
}

output "glue_role_arn" {
  value       = aws_iam_role.glue.arn
  description = "Glue crawler role ARN"
}

