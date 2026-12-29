# AWS Serverless Thumbnail & Notification

Upload an image to S3, get a thumbnail, and receive an email with a pre-signed URL (valid up to 15 minutes). Provisioned with Terraform.

## Architecture

```mermaid
flowchart LR
    U[User] -->|1. Upload| S1[(S3 source)]
    S1 -->|2. Event| L[Lambda]
    L -->|3. Save thumbnail| S2[(S3 thumbnails)]
    L -->|4. Publish pre-signed URL| SNS[SNS topic]
    SNS -->|5. Email| E[Subscriber]
```

## AWS services

S3, Lambda (Python 3.13, Pillow layer), SNS, IAM, CloudWatch Logs

## Project structure

| File | Purpose |
|---|---|
| `providers.tf` | Terraform and provider configuration |
| `variables.tf` | Input variables |
| `s3.tf` | Source and thumbnail buckets |
| `sns.tf` | Lookup of the existing SNS topic |
| `iam.tf` | Lambda role and policies |
| `lambda.tf` | Function, layer, log group |
| `trigger.tf` | S3 event notification |
| `outputs.tf` | Bucket names |
| `lambda_function.py` | Thumbnail generation code |

## Prerequisites

- Terraform >= 1.5
- AWS CLI with configured credentials
- Python with pip
- An SNS topic `thumbnail-topic` in `eu-north-1` with a confirmed email subscription

## Deploy

```bash
pip install --platform manylinux2014_x86_64 --platform manylinux_2_28_x86_64 --implementation cp --python-version 3.13 --only-binary=:all: --target layer/python pillow
terraform init
terraform plan
terraform apply
```

## Test

```bash
aws s3 cp photo.jpg s3://<source_bucket>/
```

Supported formats: `.jpg`, `.jpeg`, `.png`. The thumbnail fits within 200x200 pixels.

## Security

- Both buckets block all public access
- The Lambda role is limited to these buckets and this topic, plus basic logging
- The pre-signed URL can expire before 15 minutes if the role's temporary credentials expire first

## Cleanup

```bash
terraform destroy
```

This deletes the buckets and their files. The SNS topic is kept.
