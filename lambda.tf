data "archive_file" "function" {
  type        = "zip"
  source_file = "${path.module}/lambda_function.py"
  output_path = "${path.module}/function.zip"
}

data "archive_file" "pillow" {
  type        = "zip"
  source_dir  = "${path.module}/layer"
  output_path = "${path.module}/pillow.zip"
}

resource "aws_lambda_layer_version" "pillow" {
  layer_name               = "${var.name}-pillow"
  filename                 = data.archive_file.pillow.output_path
  source_code_hash         = data.archive_file.pillow.output_base64sha256
  compatible_runtimes      = ["python3.13"]
  compatible_architectures = ["x86_64"]
}

resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.name}-generate"
  retention_in_days = 7
}

resource "aws_lambda_function" "this" {
  function_name    = "${var.name}-generate"
  role             = aws_iam_role.lambda.arn
  runtime          = "python3.13"
  architectures    = ["x86_64"]
  handler          = "lambda_function.lambda_handler"
  filename         = data.archive_file.function.output_path
  source_code_hash = data.archive_file.function.output_base64sha256
  layers           = [aws_lambda_layer_version.pillow.arn]
  memory_size      = 512
  timeout          = 30

  environment {
    variables = {
      THUMB_BUCKET = aws_s3_bucket.thumbs.bucket
      TOPIC_ARN    = data.aws_sns_topic.this.arn
    }
  }

  depends_on = [
    aws_iam_role_policy.access,
    aws_iam_role_policy_attachment.logs,
    aws_cloudwatch_log_group.lambda,
  ]
  lifecycle {
    ignore_changes = [
      filename,
      source_code_hash,
    ]
  }
}