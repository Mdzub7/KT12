# Task 11: Optimization, Security Review, and Cleanup

## What
- Optimize Lambda settings; audit IAM; calculate costs; destroy resources.

## How
- Use CloudWatch metrics for memory/timeout; run `tfsec` and `checkov`.

## Commands
- `plz run //:security_scan`
- `plz run //:terragrunt_destroy_dev`

## Notes
- Verify deletions in AWS Console; note resource dependencies.
