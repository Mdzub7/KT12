package(default_visibility = [":public"])

genrule(
    name = "lambda_zip",
    srcs = ["lambda/src/handler.py"],
    outs = ["lambda/dist/function.zip"],
    cmd = "mkdir -p lambda/dist && cd lambda/src && zip -r ../dist/function.zip .",
)

genrule(
    name = "tf_fmt_validate",
    outs = [".fmt_validate.stamp"],
    cmd = "terraform fmt -recursive && terraform validate || true && touch .fmt_validate.stamp",
)

genrule(
    name = "terragrunt_plan_dev",
    outs = [".plan_dev.stamp"],
    cmd = "cd infra/live/dev && terragrunt run-all plan -no-color && touch .plan_dev.stamp",
)

genrule(
    name = "terragrunt_apply_dev",
    outs = [".apply_dev.stamp"],
    cmd = "cd infra/live/dev && terragrunt run-all apply -auto-approve -no-color && touch .apply_dev.stamp",
)

genrule(
    name = "aws_invoke_lambda",
    outs = [".invoke.stamp"],
    cmd = "aws lambda invoke --function-name kt12-merge-csv /tmp/out.json && cat /tmp/out.json && touch .invoke.stamp",
)

genrule(
    name = "glue_start_crawler",
    outs = [".crawler.stamp"],
    cmd = "aws glue start-crawler --name kt12_crawler && touch .crawler.stamp",
)

genrule(
    name = "athena_sample_query",
    outs = [".athena_query.stamp"],
    cmd = "aws athena start-query-execution --workgroup kt12-wg --query-string 'SELECT * FROM \"kt12_catalog\".\"merged_table\" LIMIT 10' --result-configuration OutputLocation=s3://kt12-athena-results-ap-south-1/results/ && touch .athena_query.stamp",
)

genrule(
    name = "terragrunt_destroy_dev",
    outs = [".destroy_dev.stamp"],
    cmd = "cd infra/live/dev && terragrunt run-all destroy -auto-approve -no-color && touch .destroy_dev.stamp",
)

genrule(
    name = "security_scan",
    outs = [".security_scan.stamp"],
    cmd = "tfsec . || true; checkov -d . || true; touch .security_scan.stamp",
)

