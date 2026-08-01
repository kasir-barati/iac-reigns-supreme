output "instance_id" {
  description = "EC2 instance id — use with SSM Session Manager or aws ssm send-command."
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "Public IPv4 address. Changes if the instance is stopped/replaced (no Elastic IP)."
  value       = aws_instance.web.public_ip
}

output "url" {
  description = "Open this in a browser."
  value       = "http://${aws_instance.web.public_ip}"
}
