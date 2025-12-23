# Bootstrap Remote State

- Creates S3 bucket for Terraform remote state and DynamoDB table for state locking.
- Enables bucket versioning, server-side encryption (SSE-S3 or KMS), and blocks all public access.
- Outputs bucket ARN and lock table name for Terragrunt backend wiring.

## Inputs
- `project`: identifier for tagging
- `region`: AWS region
- `state_bucket_name`: remote state bucket name
- `dynamodb_table_name`: lock table name
- `kms_key_arn`: optional KMS key for encryption

## Outputs
- `state_bucket_arn`
- `dynamodb_table_name`

## Apply Order
- Bootstrap must be created before enabling Terragrunt remote backend in other stacks.
