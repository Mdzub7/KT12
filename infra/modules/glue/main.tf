######################
# Glue catalog 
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
variable "glue_role_arn" { type = string }
variable "database_name" { type = string  default = "kt12_catalog" }
variable "crawler_name"  { type = string  default = "kt12_crawler" }
variable "bucket_name"   { type = string }
variable "output_prefix" { type = string }

locals {
  tags = {
    Project = var.project
    Managed = "terraform"
  }
}

resource "aws_glue_catalog_database" "db" {
  name = var.database_name
}

resource "aws_glue_crawler" "crawler" {
  name          = var.crawler_name
  role          = var.glue_role_arn
  database_name = aws_glue_catalog_database.db.name
  table_prefix  = "merged_"

  s3_target {
    path = "s3://${var.bucket_name}/${var.output_prefix}/"
  }

  schema_change_policy {
    delete_behavior = "LOG"
    update_behavior = "UPDATE_IN_DATABASE"
  }

  tags = local.tags
}

output "database_name" {
  value       = aws_glue_catalog_database.db.name
  description = "Glue database name"
}

output "crawler_name" {
  value       = aws_glue_crawler.crawler.name
  description = "Glue crawler name"
}

