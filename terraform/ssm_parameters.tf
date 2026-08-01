# The endpoint name is a Terraform-managed output that the deploy workflow
# injects into `docker run --env-file`. Storing it in SSM Parameter Store
# (as opposed to hardcoding it in user-data) means we can rotate endpoints
# without a full user-data replacement.
resource "aws_ssm_parameter" "sagemaker_endpoint_name" {
  name  = "/${var.name_prefix}/SAGEMAKER_ENDPOINT_NAME"
  type  = "String"
  value = aws_sagemaker_endpoint.llama.name
}

resource "aws_ssm_parameter" "sagemaker_model_id" {
  name  = "/${var.name_prefix}/SAGEMAKER_MODEL_ID"
  type  = "String"
  value = var.jumpstart_model_id
}

resource "aws_ssm_parameter" "aws_region" {
  name  = "/${var.name_prefix}/AWS_REGION"
  type  = "String"
  value = var.aws_region
}

resource "aws_ssm_parameter" "app_env" {
  name  = "/${var.name_prefix}/APP_ENV"
  type  = "String"
  value = "prod"
}

resource "aws_ssm_parameter" "log_level" {
  name  = "/${var.name_prefix}/LOG_LEVEL"
  type  = "String"
  value = "info"
}
