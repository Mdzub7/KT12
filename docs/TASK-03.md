# Task 3: Lambda Function

## What
- Python Lambda merges two CSVs using Pandas and writes result to S3.

## How
- `lambda/src/handler.py` reads S3 keys, uses Pandas `merge` on `id`, writes CSV.
- AWS Data Wrangler layer provides Pandas to avoid native packaging.
- Terraform `infra/modules/lambda` configures env vars, memory, timeout, logs.

## Commands
- `plz run //:lambda_zip`
- `cd infra/live/dev/lambda && terragrunt apply`
- `plz run //:aws_invoke_lambda`

## Notes
- CloudWatch logs and cost optimization documented.
