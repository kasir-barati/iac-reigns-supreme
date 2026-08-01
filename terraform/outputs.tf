output "ecr_repository_url" {
  description = "ECR repo URL for the NestJS image."
  value       = aws_ecr_repository.app.repository_url
}

output "instance_id" {
  description = "EC2 instance id."
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "Public IPv4 address."
  value       = aws_instance.web.public_ip
}

output "graphql_url" {
  description = "Open this in a browser for the Apollo landing page."
  value       = "http://${aws_instance.web.public_ip}/graphql"
}
