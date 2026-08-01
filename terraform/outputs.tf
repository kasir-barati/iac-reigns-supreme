output "ecr_repository_url" {
  description = "ECR repo URL for the Python app image."
  value       = aws_ecr_repository.app.repository_url
}

output "sagemaker_endpoint_name" {
  description = "Name of the SageMaker endpoint that serves Llama-3.2-1B-Instruct."
  value       = aws_sagemaker_endpoint.llama.name
}

output "sagemaker_endpoint_arn" {
  description = "ARN of the SageMaker endpoint."
  value       = aws_sagemaker_endpoint.llama.arn
}

output "sagemaker_endpoint_type" {
  description = "'serverless' or 'realtime' — depends on var.use_serverless_inference."
  value       = var.use_serverless_inference ? "serverless" : "realtime"
}

output "instance_id" {
  description = "EC2 instance id."
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "Public IPv4 of the app EC2. Changes on stop/replace."
  value       = aws_instance.web.public_ip
}

output "graphql_url" {
  description = "Open this in a browser (GraphiQL)."
  value       = "http://${aws_instance.web.public_ip}/graphql"
}
