variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "eu-central-1" # change me to your regions!
}

variable "github_owner" {
  description = "GitHub organization or user that owns the repository."
  type        = string
  default     = "kasir-barati" # change me to your github username!
}

variable "github_repo" {
  description = "GitHub repository name that will assume the CI role via OIDC."
  type        = string
  default     = "iac-reigns-supreme" # change me to your github repo name!
}

variable "state_bucket_name" {
  description = "Globally unique S3 bucket name that stores Terraform state."
  type        = string
  default     = "iac-reigns-supreme-terraform-state-bucket-kasir-barati" # change me to your S3 bucket name!
}
