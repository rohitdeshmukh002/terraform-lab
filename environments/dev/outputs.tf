
output "instance_name" {
  value = aws_instance.dev_server.tags["Name"]
}

output "instance_type" {
  value = aws_instance.dev_server.instance_type
}
