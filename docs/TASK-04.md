# Task 4: Deploy Infrastructure with Terragrunt

## What
- Deploy IAM, S3, Lambda, Glue, Athena, CloudWatch with Terragrunt.

## How
- Root `infra/live/terragrunt.hcl` sets remote state.
- Per-module HCLs in `infra/live/dev/*` consume Terraform modules.

## Commands
- `plz run //:tf_fmt_validate`
- `plz run //:terragrunt_plan_dev`
- `plz run //:terragrunt_apply_dev`

## Notes
- State locking via DynamoDB; run order and dependencies documented.
