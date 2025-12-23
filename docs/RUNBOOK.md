# Runbook: Deploy and Operate KT-12 Pipeline

## Prerequisites
- AWS CLI configured; Terraform, Terragrunt, Please (`plz`) installed.
- Permissions to create IAM, S3, Lambda, Glue, Athena, CloudWatch resources.

## Bootstrap
- `plz run //:lambda_zip`
- `cd infra/live/bootstrap && terragrunt apply`

## Deploy (Dev)
- `plz run //:tf_fmt_validate`
- `plz run //:terragrunt_plan_dev`
- `plz run //:terragrunt_apply_dev`

## Execute Pipeline
- Upload sample CSVs (see TASK-02)
- `plz run //:aws_invoke_lambda`
- Check S3 output and CloudWatch logs

## Glue 
- `plz run //:glue_start_crawler`

## Athena
- `plz run //:athena_sample_query`

## Cleanup
- `plz run //:terragrunt_destroy_dev`
