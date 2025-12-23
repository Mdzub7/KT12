# Task 1: IAM Roles with Least Privilege

## What
- Create Lambda and Glue IAM roles with minimal permissions.

## How
- Terraform `infra/modules/iam` creates roles, inline policies, and trust policies.
- S3 access scoped to specific prefixes; CloudWatch Logs restricted to required actions.

## Commands
- `cd infra/live/dev/iam && terragrunt plan`
- `terragrunt apply`

## Notes
- Identity-based vs resource-based policies explained; diagrams to be added.
