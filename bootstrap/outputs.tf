output "state_bucket_name" {
  description = "S3 bucket that stores Terraform state files for every feature branch."
  value       = aws_s3_bucket.tf_state.id
}

output "state_bucket_arn" {
  description = "ARN of the Terraform state bucket."
  value       = aws_s3_bucket.tf_state.arn
}

output "github_actions_role_arn" {
  description = "ARN of the IAM role that GitHub Actions assumes via OIDC. Store this in the AWS_ROLE_ARN GitHub secret."
  value       = aws_iam_role.github_actions.arn
}

output "aws_region" {
  description = "AWS region used by the bootstrap stack."
  value       = var.aws_region
}

output "aws_account_id" {
  description = "AWS account ID the bootstrap runs against."
  value       = data.aws_caller_identity.current.account_id
}
