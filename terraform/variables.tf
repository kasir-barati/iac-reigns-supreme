variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "eu-central-1"
}

variable "instance_type" {
  description = "EC2 instance type. Free tier: t3.micro."
  type        = string
  default     = "t3.micro"
}

variable "name_prefix" {
  description = "Prefix used for names/tags on every resource in this stack."
  type        = string
  default     = "hello-world"
}
