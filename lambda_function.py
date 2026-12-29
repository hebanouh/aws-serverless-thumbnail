import io
import os
from urllib.parse import unquote_plus

import boto3
from botocore.config import Config
from PIL import Image, ImageOps

REGION = os.environ["AWS_REGION"]
THUMB_BUCKET = os.environ["THUMB_BUCKET"]
TOPIC_ARN = os.environ["TOPIC_ARN"]

s3 = boto3.client(
    "s3",
    region_name=REGION,
    endpoint_url=f"https://s3.{REGION}.amazonaws.com",
    config=Config(signature_version="s3v4"),
)
sns = boto3.client("sns")


def lambda_handler(event, context):
    for record in event["Records"]:
        bucket = record["s3"]["bucket"]["name"]
        key = unquote_plus(record["s3"]["object"]["key"])

        if not key.lower().endswith((".jpg", ".jpeg", ".png")):
            print(f"Skipped unsupported file: {key}")
            continue

        body = s3.get_object(Bucket=bucket, Key=key)["Body"].read()
        image = ImageOps.exif_transpose(Image.open(io.BytesIO(body)))
        image.thumbnail((200, 200))

        if key.lower().endswith(".png"):
            fmt, content_type = "PNG", "image/png"
        else:
            fmt, content_type = "JPEG", "image/jpeg"
            image = image.convert("RGB")

        buffer = io.BytesIO()
        image.save(buffer, format=fmt)

        thumb_key = f"thumb-{key}"
        s3.put_object(
            Bucket=THUMB_BUCKET,
            Key=thumb_key,
            Body=buffer.getvalue(),
            ContentType=content_type,
        )

        url = s3.generate_presigned_url(
            "get_object",
            Params={"Bucket": THUMB_BUCKET, "Key": thumb_key},
            ExpiresIn=900,  # 15 minutes
        )

        sns.publish(
            TopicArn=TOPIC_ARN,
            Subject="Your thumbnail is ready",
            Message=f"Thumbnail for {key} (valid up to 15 minutes):\n\n{url}",
        )

    return {"statusCode": 200}