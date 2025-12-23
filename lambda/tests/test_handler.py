import os
import io
import types
import json
import pandas as pd

# import handler after setting env to avoid missing keys
os.environ["BUCKET"] = "dummy"
os.environ["INPUT_PREFIX"] = "input"
os.environ["OUTPUT_PREFIX"] = "output"

from lambda.src import handler as h

class StubS3:
    def __init__(self, files):
        self.files = files

    def get_object(self, Bucket, Key):
        return {"Body": io.BytesIO(self.files[Key])}

    def put_object(self, Bucket, Key, Body):
        # capture output for assertion
        self.output = {"Bucket": Bucket, "Key": Key, "Body": Body}

def test_merge_inner_join():
    # prepare two CSVs with overlapping ids
    csv1 = b"id,a\n1,foo\n2,bar\n"
    csv2 = b"id,b\n2,baz\n3,qux\n"

    stub = StubS3({
        "input/input1.csv": csv1,
        "input/input2.csv": csv2,
    })

    # monkeypatch S3 client
    h._s3 = lambda: stub

    res = h.lambda_handler({}, types.SimpleNamespace())
    assert res["status"] == "ok"
    assert res["records"] == 1
    assert res["output_key"].startswith("output/")

