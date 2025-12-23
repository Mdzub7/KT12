# KT-12 AWS Data Pipeline Architecture

- Components: S3 (input/output), Lambda (merge), Glue Crawler + Catalog, Athena, CloudWatch, IAM, Remote State.
- Flow: Upload CSVs → Lambda merges → output to S3 → Glue crawls → Athena queries.
- Security: Least-privilege IAM roles, S3 block public access, encryption, remote state with locks.

## Diagram
- [Placeholder for architecture diagram]

## Interactions
- Lambda reads `input/`, writes `output/` under data bucket.
- Glue crawler scans `output/` and populates Glue Catalog.
- Athena workgroup queries data using Glue schema with results in dedicated bucket.
