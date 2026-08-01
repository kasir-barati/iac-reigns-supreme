variable "aws_region" {
  description = "AWS region."
  type        = string
  default     = "eu-central-1"
}

variable "instance_type" {
  description = "EC2 instance type for both backend and frontend."
  type        = string
  default     = "t3.micro"
}

variable "app_port" {
  description = "Container port both apps listen on."
  type        = number
  default     = 3000
}
