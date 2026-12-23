output "public_ip" {
  description = "Public IP of the python nginx ec2 instance"
  value       = aws_instance.web_instance.public_ip
}

output "web_url" {
  description = "AWS instance web url"
  value       = "http://${aws_instance.web_instance.public_ip}"
}
