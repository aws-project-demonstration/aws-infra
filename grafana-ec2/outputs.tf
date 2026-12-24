output "grafana_public_ip" {
  description = "Public IP of the Grafana EC2 instance."
  value       = aws_instance.grafana.public_ip
}

output "grafana_public_dns" {
  description = "Public DNS of the Grafana EC2 instance."
  value       = aws_instance.grafana.public_dns
}

output "grafana_url" {
  description = "Grafana UI URL."
  value       = "http://${aws_instance.grafana.public_ip}:${var.grafana_port}"
}

output "instance_id" {
  description = "EC2 instance ID."
  value       = aws_instance.grafana.id
}
