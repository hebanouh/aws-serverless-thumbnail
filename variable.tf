variable "region" {
  type    = string
  default = "eu-north-1"
}

variable "name" {
  type    = string
  default = "tf-thumbnail"
}

variable "topic_name" {
  type        = string
  default     = "thumbnail-topic"
  description = "Existing SNS topic with a confirmed email subscription"
}