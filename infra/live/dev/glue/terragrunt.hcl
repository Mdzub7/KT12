terraform {
  source = "../../../modules/glue"
}

include "root" {
  path = "../../terragrunt.hcl"
}

dependencies {
  paths = ["../iam", "../s3"]
}

inputs = {
  project       = "kt12"
  region        = "ap-south-1"
  glue_role_arn = dependency.iam.outputs.glue_role_arn
  database_name = "kt12_catalog"
  crawler_name  = "kt12_crawler"
  bucket_name   = "kt12-prarambh-data"
  output_prefix = "kt12-prarambh-training-output"
}

