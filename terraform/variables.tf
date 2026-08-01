variable "aws_region" {
  description = "AWS region."
  type        = string
  default     = "eu-central-1"
}

variable "bucket_name" {
  description = "Globally unique bucket name that hosts the site."
  type        = string
  default     = "iac-reigns-supreme-reactjs-kasir-barati"
}
