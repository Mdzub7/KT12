# Bootstrap stack without remote backend

terraform {
  source = "../../modules/bootstrap"
}

inputs = {
  project             = "kt12"
  region              = "ap-south-1"
  state_bucket_name   = "kt12-tfstate-ap-south-1"
  dynamodb_table_name = "kt12-tf-locks"
}

