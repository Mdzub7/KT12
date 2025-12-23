# S3 Buckets for Data Pipeline

- Creates primary data bucket and Athena query results bucket.
- Enforces block public access, versioning, and SSE (SSE-S3 or KMS).
- Input and output prefixes are provided via variables for IAM scoping.

## Inputs
- `project`, `region`
- `data_bucket_name`
- `input_prefix`, `output_prefix`
- `use_kms`, `kms_key_arn`

## Outputs
- `data_bucket_arn`
- `athena_results_bucket`
