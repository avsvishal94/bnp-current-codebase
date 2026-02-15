output "vm_ids" {
  description = "List of created VM resource IDs"
  value       = cibcloud_redhat_vmware_iv2.vm[*].id
}

output "vm_names" {
  description = "List of created VM names"
  value       = cibcloud_redhat_vmware_iv2.vm[*].name
}

output "vm_count" {
  description = "Number of VMs created"
  value       = var.vm_count
}
