terraform {
  source = "../../../modules/lambda"
}

include "root" {
  path = "../../terragrunt.hcl"
}

dependencies {
  paths = ["../s3", "../iam"]
}

inputs = {
  project                 = "kt12"
  region                  = "ap-south-1"
  lambda_role_arn         = dependency.iam.outputs.lambda_role_arn
  function_name           = "kt12-merge-csv"
  artifact_path           = "../../../lambda/dist/function.zip"
  handler                 = "handler.lambda_handler"
  runtime                 = "python3.9"
  timeout                 = 60
  memory_size             = 1024
  bucket_name             = "kt12-prarambh-data"
  input_prefix            = "kt12-prarambh-training-input"
  output_prefix           = "kt12-prarambh-training-output"
  data_wrangler_layer_arn = "arn:aws:lambda:ap-south-1:336392948345:layer:AWSDataWrangler-Python39:1"
}

