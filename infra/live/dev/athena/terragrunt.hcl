terraform {
  source = "../../../modules/athena"
}

include "root" {
  path = "../../terragrunt.hcl"
}

dependencies {
  paths = ["../s3"]
}

inputs = {
  project         = "kt12"
  region          = "ap-south-1"
  workgroup_name  = "kt12-wg"
  results_bucket  = dependency.s3.outputs.athena_results_bucket
}

