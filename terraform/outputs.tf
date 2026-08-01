output "bucket_name" {
  description = "S3 bucket that hosts the static site."
  value       = aws_s3_bucket.site.id
}

output "website_endpoint" {
  description = "S3 static-website endpoint. Open this in a browser."
  value       = "http://${aws_s3_bucket_website_configuration.site.website_endpoint}"
}
