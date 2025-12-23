## Overview
- Implement Tasks 1–12 on AWS using Terraform modules orchestrated by Terragrunt, and wrap build/deploy/test/scans with `plz` targets.
- Follow least-privilege IAM, remote state (S3 + DynamoDB), and CI-friendly, reproducible workflows.
- Deliver fully documented code (module READMEs + task docs), with line/block comments in Terraform and Python.

## Tools & Versions
- Terraform `>= 1.6`, AWS Provider `~> 5.x`
- Terragrunt `>= 0.54` for DRY config + remote backend
- Please Build (`plz`) for packaging Lambda, running linters, terraform validate/plan/apply, and test orchestration
- Validation/Quality: `tflint`, `terraform fmt/validate`, `tfsec`, `checkov`
- AWS Data Wrangler Layer for Pandas in Lambda (region-specific ARN), CloudWatch Logs

## Repository Structure
- `infra/`
  - `modules/`
    - `s3/` — input/output buckets, encryption, block public access, versioning
    - `iam/` — Lambda role/policies, Glue crawler role/policies, trust policies
    - `lambda/` — function, permissions, log group, env vars, IAM attachments
    - `glue/` — database, crawler, restricted S3 targets, optional classifiers
    - `athena/` — workgroup, result location, resource policies if needed
    - `cloudwatch/` — log groups, retention, basic alarms (optional)
    - `bootstrap/` — remote state S3 bucket + DynamoDB lock (one-time)
  - `live/`
    - `terragrunt.hcl` — common remote state, provider and retry settings
    - `dev/`, `prod/` — per-env `terragrunt.hcl` consuming modules with inputs
- `lambda/`
  - `src/handler.py` — S3 read, Pandas merge on `id`, S3 write
  - `requirements.txt` — minimal deps (prefer AWS layer for Pandas)
  - `BUILD` — `plz` rules to zip code, run unit tests
- `build/`
  - `.plzconfig` — Please build config
  - global `BUILD` — targets to run lint/validate/plan/apply/destroy, scans
- `docs/`
  - `TASK-01.md` … `TASK-12.md` — per-task what/how, commands, screenshots
  - `ARCHITECTURE.md` — diagram + component interactions
  - `RUNBOOK.md` — end-to-end execution steps, troubleshooting matrix

## Configuration & Parameters
- `landid` variable propagated via Terragrunt inputs, used in resource names (e.g., `<landid>-prarambh-training-input/output`).
- Region, environment (`env`), and S3 state bucket names defined in `live/terragrunt.hcl`.
- Strict provider versions and module version pinning.

## Security & Least Privilege
- Lambda role:
  - `logs:CreateLogGroup`, `logs:CreateLogStream`, `logs:PutLogEvents`
  - `s3:GetObject` on `input/` prefix; `s3:PutObject` on `output/` prefix
  - `s3:ListBucket` with `s3:prefix` condition for `input/` and `output/`
- Glue crawler role:
  - Attach `service-role/AWSGlueServiceRole` for catalog writes
  - Restrict S3 to `output/` prefix only
  - Limit Glue actions to crawler/database/table operations needed by catalog
- S3 buckets:
  - Block Public Access, SSE-S3 or SSE-KMS, bucket policy scoped to IAM roles
  - Least-privilege resource policies using `Principal` and prefix conditions
- CloudWatch Logs: retention limits per env; optional simple alarms for Lambda errors
- Validation: `tfsec`/`checkov` gates via `plz`, deny broad wildcards, pin regions

## Task-by-Task Implementation

### Task 1 — IAM Roles
- Terraform `modules/iam` defines:
  - Lambda execution role + inline policies scoped to `input/` read and `output/` write
  - Glue crawler role with catalog actions and S3 read on `output/`
  - Trust policies: `lambda.amazonaws.com` and `glue.amazonaws.com`
- Outputs: role ARNs for wiring into Lambda/Glue modules
- Documentation: `docs/TASK-01.md` with diagrams of identity vs resource-based policies

### Task 2 — S3 Storage
- Terraform `modules/s3` creates buckets or verifies existing (data and athena results)
- Creates folder prefixes: `<landid>-prarambh-training-input` and `...-output`
- `plz` target generates sample CSVs and uploads via `aws s3 cp` for tests
- Documentation: naming, object key patterns, ARN structure, CLI commands

### Task 3 — Lambda Function
- Python function:
  - Read two CSVs from `input/`, merge on `id` using Pandas (via AWS Data Wrangler layer)
  - Write merged CSV to `output/` (`merged-<timestamp>.csv`)
  - Emit metrics/logs to CloudWatch
- Terraform `modules/lambda` provisions function, env vars (bucket/prefix), memory/timeout
- Unit tests under `lambda/tests` runnable by `plz test`
- Documentation: serverless model, handler signature, config, cost estimate

### Task 4 — Deploy Infra (Terragrunt)
- `infra/modules/*` consumed from `infra/live/<env>` via `terragrunt.hcl`
- Remote state configured at root + per-module working dirs
- `plz` targets wrap `terragrunt plan` and `apply` in the correct order:
  - `bootstrap` (state), then `s3`, `iam`, `lambda`, `glue`, `athena`, `cloudwatch`
- Documentation: IaC concepts, state locking details, run order

### Task 5 — Execute Pipeline
- `plz run //infra/dev:invoke-lambda` uses AWS CLI `lambda invoke`
- Validate S3 output existence and download for CSV inspection
- Documentation: end-to-end flow, error paths, logs navigation

### Task 6 — Glue Crawler
- `modules/glue` provisions database + crawler targeting `output/`
- `plz run //infra/dev:start-crawler` to start and poll until `SUCCEEDED`
- Documentation: metadata vs data, schema inspection, classifiers

### Task 7 — Athena Queries
- `modules/athena` sets workgroup and results location
- `plz run //infra/dev:athena-query` executes sample SQL via AWS CLI
- Documentation: pricing model, data scanned, result management

### Task 8 — CloudWatch Logs
- `modules/cloudwatch` sets log retention, optional basic alarms on Lambda `Errors`
- Documentation: log groups/streams, Insights queries, retention considerations

### Task 9 — Terragrunt State
- `modules/bootstrap` creates state bucket + DynamoDB lock
- Documentation: why remote state, lock mechanics, state commands (`show`, `pull`)

### Task 10 — E2E Tests
- `plz test` targets run scenarios:
  - Happy path, no overlapping IDs, large files, missing `id`, corrupted CSV
- `plz run //infra/dev:re-run-crawler` after data changes; verify Athena reflects updates
- Documentation: test matrix, troubleshooting

### Task 11 — Optimization & Cleanup
- Optimize Lambda memory/timeout based on logs; document cost calculations
- Security review via `tfsec`/`checkov` reports; tighten IAM if needed
- `plz run //infra/dev:destroy` wraps `terragrunt destroy` with dependency order
- Documentation: resource dependency notes, verification checklist

### Task 12 — Documentation & Presentation
- `docs/ARCHITECTURE.md` diagram and component overview
- `docs/RUNBOOK.md` complete setup/deploy/operate steps
- Slide deck outline in `docs/presentation/`

## Execution Flow (Plz Targets)
- `plz run //infra/bootstrap:apply` — create remote state resources
- `plz run //infra/dev:validate` — fmt/validate/tflint
- `plz run //infra/dev:plan` — dry-run infra changes
- `plz run //infra/dev:apply` — deploy IAM, S3, Lambda, Glue, Athena, CloudWatch
- `plz run //lambda:zip` — package Lambda code
- `plz test //lambda:unit_tests` — unit tests
- `plz run //infra/dev:invoke-lambda` — execute pipeline
- `plz run //infra/dev:start-crawler` — run Glue crawler
- `plz run //infra/dev:athena-query` — sample query
- `plz run //security:scan` — tfsec/checkov gates
- `plz run //infra/dev:destroy` — cleanup

## Error Handling & Quality Gates
- Terraform `variable` `validation` blocks, providers `version` pinning
- `depends_on` where order matters (e.g., IAM before Lambda)
- `tflint`, `terraform fmt/validate` mandatory before apply
- `tfsec`/`checkov` must pass; block-wide wildcards flagged
- Lambda retries/timeouts configured, structured logging, defensive S3 key checks

## Documentation Commitments
- Every module with a README: purpose, inputs/outputs, examples
- Per-task `docs/TASK-XX.md` with:
  - What was done, why, and how
  - Exact commands, expected outputs/screenshots placeholders
  - Links to code with annotated line/block comments

## Assumptions
- AWS account and baseline permissions available; region specified (default `ap-south-1` unless you prefer otherwise)
- `landid` provided at deploy time (e.g., via Terragrunt inputs)
- Pandas provided via AWS Data Wrangler layer to avoid building native wheels

## Next Step
- On approval, proceed to scaffold folders/files, implement modules and Lambda, add exhaustive comments and docs, and wire `plz` targets. Then run bootstrap → validate → plan → apply → execute → verify → cleanup, with quality gates and least-privilege checks.
