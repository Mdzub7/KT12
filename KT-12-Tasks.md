## 📋 TASK 1: Create IAM Roles with Least Privilege

### 📝 Summary
Create two IAM roles (Lambda and Glue) with minimum required permissions following AWS least privilege principle.

### 📖 Description
Learn AWS Identity and Access Management by creating separate roles for Lambda and Glue services. Lambda role needs read access to input folder and write access to output folder. Glue role needs only read access to output folder. Understand IAM policies, trust relationships, and resource-based permissions.

### 🎯 Objectives
- Understand AWS IAM concepts (roles, policies, permissions)
- Learn least privilege security principle
- Create IAM roles using Terraform
- Write restrictive S3 bucket policies
- Test permissions using AWS CLI
- Understand the difference between identity-based and resource-based policies



---

## 📋 TASK 2: Configure S3 Storage and Upload Test Data

### 📝 Summary
Verify S3 bucket exists, create folder structure, and upload two CSV test files for the data pipeline.

### 📖 Description
Work with AWS S3 object storage to set up the data pipeline's storage layer. Create two folders (<landid>-prarambh-training-input and <landid>-prarambh-training-output) and upload sample CSV files with 'id' column for testing. Learn S3 concepts like buckets, objects, keys, and ARN structure.

### 🎯 Objectives
- Understand S3 bucket structure and naming conventions
- Learn S3 object keys and folder organization
- Create CSV test files with matching 'id' columns
- Upload files using AWS CLI
- Verify file accessibility with IAM roles
- Understand S3 ARN format and usage



---

## 📋 TASK 3: Understand and Deploy Lambda Function

### 📝 Summary
Create Python Lambda function that merges two CSV files from S3 using Pandas, then deploy it using Terraform.

### 📖 Description
Learn AWS Lambda serverless computing by analyzing the data processing code. Understand how Lambda reads files from S3, merges DataFrames on 'id' column, and writes results back to S3. Study Lambda configuration parameters (memory, timeout, runtime) and environment variables. Deploy the function using Terraform and test execution.

### 🎯 Objectives
- Understand serverless architecture and Lambda execution model
- Analyze Python code for data processing with Pandas
- Learn Lambda configuration (memory, timeout, handler)
- Deploy Lambda function using Terraform
- Test Lambda execution manually
- Analyze CloudWatch logs for debugging
- Calculate Lambda costs and optimize settings



---

## 📋 TASK 4: Deploy Infrastructure with Terraform

### 📝 Summary
Deploy complete AWS infrastructure (IAM, Lambda, Glue, CloudWatch) using Terragrunt.

### 📖 Description
Learn Infrastructure as Code by deploying all resources using Terraform. Understand Terraform modules, variables, outputs, and state management. Use Terragrunt to configure remote state backend in S3 with DynamoDB locking. Execute terragrunt plan to preview changes, then terragrunt apply to create resources.



### 🎯 Objectives
- Understand Infrastructure as Code (IaC) concepts
- Learn Terraform project structure and modules
- Configure Terragrunt for state management
- Execute deployment with terragrunt apply
- Verify resources created in AWS Console
- Understand resource dependencies
- Learn state file management and locking



---

## 📋 TASK 5: Execute the Data Pipeline

### 📝 Summary
Run the complete data pipeline end-to-end by invoking Lambda function and verifying merged output file.

### 📖 Description
Execute the deployed pipeline by manually invoking Lambda function using AWS CLI. Monitor execution through CloudWatch logs, verify output file is created in S3, and download it to validate the merge operation. Learn how to troubleshoot failures and understand execution flow.

### 🎯 Objectives
- Invoke Lambda function using AWS CLI
- Monitor Lambda execution in real-time
- Analyze CloudWatch logs for debugging
- Verify output file created in S3
- Download and inspect merged CSV file
- Troubleshoot common execution errors
- Understand end-to-end data flow



---

## 📋 TASK 6: Configure and Run AWS Glue Crawler

### 📝 Summary
Start Glue crawler to automatically detect schema of merged CSV file and create Athena-queryable table.

### 📖 Description
Learn AWS Glue Data Catalog by running the crawler that scans the output folder, infers CSV schema, and creates a table in Glue database. Understand the difference between metadata (Glue) and data storage (S3). Verify table creation and inspect schema in Glue Console.

### 🎯 Objectives
- Understand Glue Data Catalog concepts
- Start and monitor Glue crawler execution
- Verify table creation in Glue database
- Inspect detected schema and data types
- Understand metadata vs data storage separation
- Learn crawler configuration (schedule, classifiers)
- Troubleshoot crawler failures



---

## 📋 TASK 7: Query Data with Amazon Athena

### 📝 Summary
Run SQL queries on the merged data using Amazon Athena to analyze results without loading data into a database.

### 📖 Description
Learn serverless SQL querying with Athena. Execute SELECT queries to view merged data, perform aggregations, apply filters, and analyze query performance. Understand how Athena queries data directly from S3 using Glue schema. Learn about query costs and optimization techniques.

### 🎯 Objectives
- Understand Athena serverless query engine
- Write SQL queries (SELECT, WHERE, GROUP BY)
- Execute queries using AWS CLI and Console
- Analyze query execution time and data scanned
- Download query results
- Understand Athena pricing model
- Learn query optimization techniques
- Configure Athena result location in S3



---

## 📋 TASK 8: Monitor with CloudWatch Logs

### 📝 Summary
Use CloudWatch to monitor Lambda and Glue execution logs, analyze errors, and set up basic alarms.

### 📖 Description
Learn AWS CloudWatch for logging and monitoring. Analyze Lambda execution logs to understand performance metrics (duration, memory usage). Review Glue crawler logs to verify successful runs. Understand log groups, log streams, and retention policies. Optionally set up alarms for failures.

### 🎯 Objectives
- Understand CloudWatch Logs concepts
- View Lambda execution logs and metrics
- Analyze Glue crawler logs
- Search logs for specific errors or patterns
- Understand log retention policies
- Calculate CloudWatch costs
- Set up basic CloudWatch alarms (optional)
- Use CloudWatch Insights for log analysis



---

## 📋 TASK 9: Understand Terragrunt and State Management

### 📝 Summary
Learn how Terragrunt manages Terraform state files remotely in S3 with DynamoDB locking to enable team collaboration.

### 📖 Description
Understand the purpose of Terraform state files and why remote backends are critical for team environments. Learn how Terragrunt simplifies backend configuration and provides DRY (Don't Repeat Yourself) principles. Inspect state file structure, understand state locking with DynamoDB, and learn state management best practices.

### 🎯 Objectives
- Understand Terraform state file purpose
- Learn remote backend benefits vs local state
- Understand DynamoDB state locking mechanism
- Inspect state file structure in S3
- Learn why state files contain sensitive data
- Understand Terragrunt advantages over Terraform
- Learn state management commands (list, show, pull)
- Understand state file recovery procedures



---

## 📋 TASK 10: End-to-End Testing Scenarios

### 📝 Summary
Test the complete pipeline with various scenarios including happy path, edge cases, and failure conditions.

### 📖 Description
Perform comprehensive testing by running the pipeline with different input data. Test normal scenarios (matching IDs), edge cases (no matching IDs, large files), and error scenarios (missing columns, corrupted files). Document results and learn troubleshooting techniques.

### 🎯 Objectives
- Test happy path with valid matching data
- Test edge case: No overlapping IDs
- Test edge case: Large files (10,000+ rows)
- Test error: Missing 'id' column
- Test error: Corrupted CSV files
- Re-run Glue crawler after data changes
- Verify Athena reflects updated data
- Document all test results
- Learn systematic troubleshooting approach



---

## 📋 TASK 11: Optimization, Security Review, and Cleanup

### 📝 Summary
Optimize Lambda configuration, perform security audit, calculate costs, and clean up all AWS resources.

### 📖 Description
Analyze Lambda performance to optimize memory and timeout settings. Review IAM policies for security best practices. Calculate total AWS costs for the project. Finally, use terragrunt destroy to remove all resources and verify cleanup in AWS Console.

### 🎯 Objectives
- Analyze Lambda memory usage and optimize settings
- Review IAM policies for least privilege compliance
- Calculate monthly AWS costs for the pipeline
- Identify cost optimization opportunities
- Perform security audit checklist
- Clean up resources with terragrunt destroy
- Verify all resources deleted in AWS Console
- Understand resource dependencies during deletion



---

## 📋 TASK 12: Documentation and Presentation

### 📝 Summary
Create comprehensive project documentation and prepare a presentation explaining the architecture and implementation.

### 📖 Description
Document the complete project with architecture diagrams, setup instructions, troubleshooting guide, and lessons learned. Create a presentation explaining the data pipeline, AWS services used, and key technical decisions. Prepare to demonstrate the working pipeline.

### 🎯 Objectives
- Create architecture diagram showing all components
- Write setup and deployment instructions
- Document troubleshooting common issues
- Prepare technical presentation (15-20 slides)
- Include cost analysis and optimization recommendations
- Document lessons learned and best practices
- Prepare live demo of the pipeline
- Answer technical questions about implementation