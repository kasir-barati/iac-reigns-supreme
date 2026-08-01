# App config lives in SSM Parameter Store. The deploy workflow reads these
# at deploy time and passes them as env vars to `docker run`.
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
