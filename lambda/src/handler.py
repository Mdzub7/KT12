import os  # read environment variables for configuration
import io  # in-memory byte buffers used to avoid temp files
import boto3  # AWS SDK client used to access S3
import pandas as pd  # DataFrame library provided via AWS Data Wrangler layer

def _s3():
    # construct an S3 client; reusing a single client improves cold start
    return boto3.client("s3")

def lambda_handler(event, context):
    # extract runtime configuration from environment variables
    bucket = os.environ["BUCKET"]
    input_prefix = os.environ["INPUT_PREFIX"]
    output_prefix = os.environ["OUTPUT_PREFIX"]

    # define expected input keys under the input prefix
    key1 = f"{input_prefix}/input1.csv"
    key2 = f"{input_prefix}/input2.csv"

    # download both CSV objects from S3
    obj1 = _s3().get_object(Bucket=bucket, Key=key1)
    obj2 = _s3().get_object(Bucket=bucket, Key=key2)

    # read CSV bodies into DataFrames
    df1 = pd.read_csv(io.BytesIO(obj1["Body"].read()))
    df2 = pd.read_csv(io.BytesIO(obj2["Body"].read()))

    # merge on the common 'id' column (inner join)
    merged = pd.merge(df1, df2, on="id", how="inner")

    # write merged result back to S3 under the output prefix
    out_key = f"{output_prefix}/merged.csv"
    buf = io.BytesIO()
    merged.to_csv(buf, index=False)
    buf.seek(0)
    _s3().put_object(Bucket=bucket, Key=out_key, Body=buf.getvalue())

    # return a small status payload for observability
    return {"status": "ok", "records": len(merged), "output_key": out_key}
