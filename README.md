# KT-12 AWS Data Pipeline

Author: Mohammed Zubair A

## Purpose
- Build a secure, least-privilege, serverless data pipeline on AWS using Terraform (modules), Terragrunt (orchestration/state), and Please Build (`plz`) for reproducible build/deploy/test.
- Merge two input CSVs in S3 via Lambda, store results, crawl schema with Glue, and query with Athena. Monitor via CloudWatch.

## Why This Design
- Serverless reduces ops overhead and scales on demand.
- Terragrunt centralizes remote state and DRY configuration across environments.
- Strict IAM and S3 resource policies enforce least privilege and reduce blast radius.
- `plz` targets provide consistent, CLI-first workflows for engineers and CI.

## Tools 
- Terraform >= 1.6, AWS Provider ~> 5.x
- Terragrunt >= 0.54
- Please Build (`plz`)
- Quality Gates: `terraform fmt/validate`, `tflint` (optional), `tfsec`, `checkov`
- AWS Data Wrangler Layer for Pandas in Lambda

## Repository Structure
```
infra/
  modules/
    bootstrap/      # Remote state S3 + DynamoDB locks
    s3/             # Data bucket + Athena results bucket
    iam/            # Lambda + Glue roles/policies
    lambda/         # Lambda function provisioning
    glue/           # Glue Catalog database + crawler
    athena/         # Athena workgroup + results location
    cloudwatch/     # Log group + retention
  live/
    terragrunt.hcl  # Root remote backend + shared inputs
    bootstrap/      # One-time state bootstrap stack
    dev/
      s3/ iam/ lambda/ glue/ athena/  # Per-module env stacks
lambda/
  src/handler.py    # Lambda merge on 'id', S3 in/out
  tests/test_handler.py
samples/
  input1.csv, input2.csv
BUILD, .plzconfig
docs/
  ARCHITECTURE.md, RUNBOOK.md, TASK-01..12.md
```

## Concepts
- IAM (Identity vs Resource Policies): Roles attached to Lambda/Glue define allowed actions; S3 bucket policy can further constrain principals and prefixes.
- S3: Buckets for data and Athena results with block public access, versioning, server-side encryption (SSE-S3 or KMS). Prefixes organize inputs/outputs.
- Lambda: Short-lived compute reading two CSVs from `input/`, merging on `id`, and writing `merged.csv` to `output/`. Uses Pandas via AWS Data Wrangler layer.
- Glue: Crawler scans `output/` to infer schema and populate the Glue Data Catalog, enabling Athena queries.
- Athena: Serverless SQL engine reading S3 data using Glue metadata; results written to an S3 bucket.
- CloudWatch: Centralized logs and retention; optional alarms.
- Terragrunt State: Remote backend in S3, DynamoDB locking prevents concurrent writes.

## Security 
- Lambda role: `logs:*` (minimal), `s3:GetObject` on `input/` only, `s3:PutObject` on `output/` only, limited `s3:ListBucket` with `s3:prefix` conditions.
- Glue role: Read-only to `output/` in S3, minimal Glue Catalog actions; attach `service-role/AWSGlueServiceRole`.
- S3: Block public access, encryption, versioning; restrict policies to principals and prefixes.
- Workflows enforced by `tfsec`/`checkov` scans.

## Module-by-Module — What, Why, How, Commands

### 1) `infra/modules/bootstrap`
- What: Create remote state bucket and lock table.
- Why: Team-safe Terraform state with locking.
- How: S3 (`versioning`, `SSE`), `aws_s3_bucket_public_access_block`, DynamoDB (`hash_key=LockID`).
- Execute:
  - `cd infra/live/bootstrap`
  - `terragrunt apply`

### 2) `infra/modules/s3`
- What: Data bucket `kt12-prarambh-data` and Athena results bucket `kt12-athena-results-ap-south-1`.
- Why: Durable storage for inputs/outputs and query results.
- How: Block public access, versioning, SSE-S3 (or KMS), define `input`/`output` prefixes.
- Execute:
  - `cd infra/live/dev/s3`
  - `terragrunt apply`
  - Upload samples:
    - `aws s3 cp samples/input1.csv s3://kt12-prarambh-data/kt12-prarambh-training-input/input1.csv`
    - `aws s3 cp samples/input2.csv s3://kt12-prarambh-data/kt12-prarambh-training-input/input2.csv`

### 3) `infra/modules/iam`
- What: Lambda and Glue roles/policies.
- Why: Enforce least-privilege access to exact prefixes/resources.
- How: Trust policies for `lambda.amazonaws.com` and `glue.amazonaws.com`; inline S3 and Glue policies; limited `ListBucket` with conditions.
- Execute:
  - `cd infra/live/dev/iam`
  - `terragrunt apply`

### 4) `infra/modules/lambda`
- What: Provision Lambda function `kt12-merge-csv` with env vars and logs retention.
- Why: Stateless data processing without servers.
- How: `handler.py` reads input S3 keys, merges on `id`, writes `merged.csv` under output; optional Data Wrangler layer ARN set in inputs.
- Execute:
  - `plz run //:lambda_zip`
  - `cd infra/live/dev/lambda`
  - `terragrunt apply`

### 5) `infra/modules/glue`
- What: Glue Catalog database and crawler.
- Why: Automate schema detection for Athena.
- How: Crawler targets `s3://kt12-prarambh-data/kt12-prarambh-training-output/` with update-in-database.
- Execute:
  - `cd infra/live/dev/glue`
  - `terragrunt apply`
  - `plz run //:glue_start_crawler`

### 6) `infra/modules/athena`
- What: Workgroup with enforced configuration; result location set to results bucket.
- Why: Controlled query execution context; durable results.
- How: Writes results to `s3://kt12-athena-results-ap-south-1/results/`.
- Execute:
  - `cd infra/live/dev/athena`
  - `terragrunt apply`
  - `plz run //:athena_sample_query`

### 7) `infra/modules/cloudwatch`
- What: Log group with retention for the Lambda function.
- Why: Control log storage costs and compliance.
- How: Creates `/aws/lambda/kt12-merge-csv` log group with configurable retention.
- Execute:
  - Provisioned implicitly via the Lambda module and can be overridden via CloudWatch module as needed.

## Lambda Code — What Happens
- File: `lambda/src/handler.py`
- Reads env vars `BUCKET`, `INPUT_PREFIX`, `OUTPUT_PREFIX`.
- Fetches `input1.csv` and `input2.csv` from the `input` prefix.
- Uses `pandas.merge` on `id` with inner join to produce `merged.csv`.
- Writes to `output` prefix; returns `{"status":"ok","records":N,"output_key":...}`.

## Build/Deploy/Test — plz Targets
- Package Lambda: `plz run //:lambda_zip`
- Terraform fmt/validate: `plz run //:tf_fmt_validate`
- Plan dev: `plz run //:terragrunt_plan_dev`
- Apply dev: `plz run //:terragrunt_apply_dev`
- Invoke Lambda: `plz run //:aws_invoke_lambda`
- Start Glue crawler: `plz run //:glue_start_crawler`
- Sample Athena query: `plz run //:athena_sample_query`
- Destroy dev: `plz run //:terragrunt_destroy_dev`
- Security scans: `plz run //:security_scan`

## End-to-End Execution
1. Bootstrap remote state:
   - `cd infra/live/bootstrap && terragrunt apply`
2. Package Lambda:
   - `plz run //:lambda_zip`
3. Validate Terraform:
   - `plz run //:tf_fmt_validate`
4. Plan and apply infra:
   - `plz run //:terragrunt_plan_dev`
   - `plz run //:terragrunt_apply_dev`
5. Upload inputs:
   - `aws s3 cp samples/input1.csv s3://kt12-prarambh-data/kt12-prarambh-training-input/input1.csv`
   - `aws s3 cp samples/input2.csv s3://kt12-prarambh-data/kt12-prarambh-training-input/input2.csv`
6. Invoke Lambda and verify:
   - `plz run //:aws_invoke_lambda`
   - `aws s3 ls s3://kt12-prarambh-data/kt12-prarambh-training-output/`
7. Run Glue crawler:
   - `plz run //:glue_start_crawler`
8. Query via Athena:
   - `plz run //:athena_sample_query`
9. Optional scans:
   - `plz run //:security_scan`
10. Cleanup:
   - `plz run //:terragrunt_destroy_dev`

## Testing
- Unit tests:
  - `lambda/tests/test_handler.py` uses a stub S3 client to validate the inner join and output key.
- E2E Scenarios (see `docs/TASK-10.md`): matching IDs, no overlap, large files, missing `id`, corrupted CSV.

## Troubleshooting
- Missing inputs: Ensure `input1.csv` and `input2.csv` exist under `input` prefix.
- Access denied: Verify IAM roles and S3 bucket policies; confirm prefixes/names.
- Glue not creating table: Check crawler status/logs; ensure output file exists and is readable.
- Athena errors: Confirm workgroup and results location; ensure Glue database/table exist.

## Cost & Optimization
- Lambda: Tune `memory_size` and `timeout` based on CloudWatch metrics.
- S3: Use lifecycle policies if storing many outputs; keep log retention minimal.
- Athena: Optimize queries and partitioning (future enhancement) to reduce data scanned.

## Notes & Assumptions
- Default region: `ap-south-1`. Update Terragrunt `locals` if needed.
- Data Wrangler layer ARN: Provided for Python 3.9 in `ap-south-1`, replace when changing runtime/region.
- Resource names include project identifiers for clarity and isolation.

## References
- Detailed per-task docs: `docs/TASK-01.md` … `docs/TASK-12.md`
- Architecture: `docs/ARCHITECTURE.md`
- Runbook: `docs/RUNBOOK.md`

---
© Mohammed Zubair A
