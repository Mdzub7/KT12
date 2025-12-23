# Task 2: S3 Storage and Test Data

## What
- Verify bucket, create input/output prefixes, upload two CSV test files.

## How
- Terraform `infra/modules/s3` creates buckets with encryption and blocking public access.
- Use `aws s3 cp` to upload `input1.csv` and `input2.csv`.

## Commands
- `cd infra/live/dev/s3 && terragrunt apply`
- `aws s3 cp samples/input1.csv s3://kt12-prarambh-data/kt12-prarambh-training-input/input1.csv`
- `aws s3 cp samples/input2.csv s3://kt12-prarambh-data/kt12-prarambh-training-input/input2.csv`

## Notes
- ARN patterns and object key anatomy documented.
