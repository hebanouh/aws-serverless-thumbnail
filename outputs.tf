output "source_bucket" {
  value = aws_s3_bucket.source.bucket
}

output "thumbnail_bucket" {
  value = aws_s3_bucket.thumbs.bucket
}