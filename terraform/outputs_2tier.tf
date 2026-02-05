output "web_public_ip" {
  description = "Public IP of the web server EC2 instance"
  value       = aws_instance.web.public_ip
}

output "rds_endpoint" {
  description = "RDS endpoint"
  value       = aws_db_instance.rds.endpoint
}

output "rds_db_name" {
  description = "RDS database name"
  value       = aws_db_instance.rds.db_name
}
