# Root Terragrunt configuration

locals {
  project = "kt12"
  region  = "ap-south-1"
}

remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite"
  }
  config = {
    bucket         = "${local.project}-tfstate-${local.region}"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = local.region
    dynamodb_table = "${local.project}-tf-locks"
    encrypt        = true
  }
}

inputs = {
  project = local.project
  region  = local.region
}

