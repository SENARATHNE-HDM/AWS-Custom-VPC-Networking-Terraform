output "vpc_id" {
  description = "අලුතින් සෑදූ Custom VPC එකේ ID එක"
  value       = aws_vpc.custom_vpc.id
}

output "web_server_ip" {
  description = "වෙබ් සර්වර් එකේ Public IP ලිපිනය"
  value       = aws_instance.custom_network_server.public_ip
}