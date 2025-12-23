# Task 9: Terragrunt and State Management

## What
- Understand remote state in S3 and DynamoDB locking.

## How
- Bootstrap creates state resources; root Terragrunt config wires backend.

## Commands
- `cd infra/live/bootstrap && terragrunt apply`
- `terraform state list/show/pull` examples.

## Notes
- Sensitive data in state; recovery procedures.
