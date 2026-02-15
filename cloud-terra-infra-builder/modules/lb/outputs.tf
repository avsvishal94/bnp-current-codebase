output "lb_id" {
  description = "Load balancer resource ID"
  value       = cibcloud_avi_lb_iv2.lb.id
}

output "lb_name" {
  description = "Load balancer full name"
  value       = cibcloud_avi_lb_iv2.lb.name
}
