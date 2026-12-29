# Read the topic created in the console. Terraform will not delete it.
data "aws_sns_topic" "this" {
  name = var.topic_name
}