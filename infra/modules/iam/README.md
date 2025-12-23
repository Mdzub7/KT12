# IAM Roles

- Lambda execution role: CloudWatch Logs, limited S3 read on `input/`, limited S3 write on `output/`, constrained `ListBucket` with prefix conditions.
- Glue crawler role: limited S3 read on `output/`, minimal Glue Catalog actions, plus AWS managed `AWSGlueServiceRole` for crawler operations.
- Trust policies: Lambda and Glue services only.

## Inputs
- `project`, `region`
- `data_bucket_name`, `input_prefix`, `output_prefix`

## Outputs
- `lambda_role_arn`, `glue_role_arn`
