output "apache_ids" {
  description = "List of Apache instance IDs"
  value       = cibcloud_apache_web_iv2.apache[*].id
}

output "listen_port" {
  description = "Port Apache instances are listening on"
  value       = var.listen_port
}

output "domain" {
  description = "Domain served by Apache"
  value       = var.domain
}
