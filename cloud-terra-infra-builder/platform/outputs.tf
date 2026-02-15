output "name_prefix" {
  description = "Standard naming prefix for downstream modules"
  value       = local.name_prefix
}

output "common_tags" {
  description = "Standard tags for downstream modules"
  value       = local.common_tags
}

output "env" {
  description = "Current environment"
  value       = var.env
}

output "ecosystem" {
  description = "Current ecosystem"
  value       = var.ecosystem
}

output "region" {
  description = "Current region"
  value       = var.region
}
