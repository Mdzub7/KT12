terraform {
  source = "../../../modules/iam"
}

include "root" {
  path = "../../terragrunt.hcl"
}

dependencies {
  paths = ["../s3"]
}

inputs = {
  project          = "kt12"
  region           = "ap-south-1"
  data_bucket_name = "kt12-prarambh-data"
  input_prefix     = "kt12-prarambh-training-input"
  output_prefix    = "kt12-prarambh-training-output"
}

