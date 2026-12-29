resource "random_id" "suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "source" {
  bucket        = "${var.name}-source-${random_id.suffix.hex}"
  force_destroy = true
}

resource "aws_s3_bucket" "thumbs" {
  bucket        = "${var.name}-thumbs-${random_id.suffix.hex}"
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "all" {
  for_each = {
    source = aws_s3_bucket.source.id
    thumbs = aws_s3_bucket.thumbs.id
  }
  bucket                  = each.value
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}