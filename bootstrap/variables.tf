variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "eu-central-1"
}

variable "github_owner" {
  description = "GitHub organization or user that owns the repository."
  type        = string
  default     = "kasir-barati"
}

variable "github_repo" {
  description = "GitHub repository name that will assume the CI role via OIDC."
  type        = string
  default     = "iac-reigns-supreme"
}

variable "state_bucket_name" {
  description = "Globally unique S3 bucket name that stores Terraform state for every feature branch."
  type        = string
  default     = "iac0reigns0supreme-terraform-state-bucket-kasir-barati"
}
