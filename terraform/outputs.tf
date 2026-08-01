output "backend_ecr_repository_url" {
  description = "ECR repo for the NestJS backend image."
  value       = aws_ecr_repository.backend.repository_url
}

output "frontend_ecr_repository_url" {
  description = "ECR repo for the React frontend image."
  value       = aws_ecr_repository.frontend.repository_url
}

output "backend_instance_id" {
  description = "EC2 instance id of the backend."
  value       = aws_instance.backend.id
}

output "frontend_instance_id" {
  description = "EC2 instance id of the frontend."
  value       = aws_instance.frontend.id
}

output "backend_public_ip" {
  description = "Stable Elastic IP attached to the backend EC2."
  value       = aws_eip.backend.public_ip
}

output "frontend_public_ip" {
  description = "Auto-assigned public IP of the frontend EC2. Changes on stop/replace."
  value       = aws_instance.frontend.public_ip
}

output "backend_url" {
  description = "Base URL for API calls. Used as VITE_API_URL when building the frontend image."
  value       = "http://${aws_eip.backend.public_ip}"
}

output "backend_swagger_url" {
  description = "Swagger UI."
  value       = "http://${aws_eip.backend.public_ip}/api/docs"
}

output "frontend_url" {
  description = "Open this to see the users table."
  value       = "http://${aws_instance.frontend.public_ip}"
}
