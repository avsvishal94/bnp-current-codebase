output "platform" {
  description = "Platform metadata"
  value = {
    name_prefix = module.platform.name_prefix
    env         = module.platform.env
    ecosystem   = module.platform.ecosystem
    region      = module.platform.region
  }
}

output "vm" {
  description = "VM deployment details"
  value = {
    ids   = module.vm.vm_ids
    names = module.vm.vm_names
    count = module.vm.vm_count
  }
}

output "apache" {
  description = "Apache deployment details"
  value = {
    ids         = module.apache.apache_ids
    domain      = module.apache.domain
    listen_port = module.apache.listen_port
  }
}

output "lb" {
  description = "Load balancer details"
  value = {
    id   = module.lb.lb_id
    name = module.lb.lb_name
  }
}
