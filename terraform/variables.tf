variable "aws_region" {
  description = "AWS region."
  type        = string
  default     = "eu-central-1"
}

variable "name_prefix" {
  description = "Prefix used for names/tags."
  type        = string
  default     = "dockerized-reactjs"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "app_port" {
  description = "Container port that Express listens on."
  type        = number
  default     = 3000
}
