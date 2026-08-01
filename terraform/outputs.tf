output "ecr_repository_url" {
  description = "ECR repo URL for the FastAPI image."
  value       = aws_ecr_repository.app.repository_url
}

output "instance_id" {
  description = "EC2 instance id."
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "Public IPv4 of the app EC2. Changes on stop/replace."
  value       = aws_instance.web.public_ip
}

output "swagger_url" {
  description = "Open this in a browser."
  value       = "http://${aws_instance.web.public_ip}/docs"
}
