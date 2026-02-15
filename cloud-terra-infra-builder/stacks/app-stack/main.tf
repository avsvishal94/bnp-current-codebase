################################################################################
# app-stack — Composition layer
# Wires platform + workload modules. No resource definitions here.
# All values come from Jenkins-generated tfvars.
################################################################################

module "platform" {
  source = "../../platform"

  ecosystem   = var.ecosystem
  env         = var.env
  region      = var.region
  country     = var.country
  owner_uid   = var.owner_uid
  app_name    = var.app_name
  cost_center = var.cost_center
}

# ---------- Workloads ----------

module "vm" {
  source = "../../modules/redhatvm"

  name_prefix    = module.platform.name_prefix
  vm_name        = var.vm_name
  vm_count       = var.vm_count
  cpu            = var.vm_cpu
  ram            = var.vm_ram
  os_version     = var.vm_os_version
  site           = var.vm_site
  timezone       = var.vm_timezone
  data_disk_size = var.vm_data_disk_size
  tags           = module.platform.common_tags
}

module "apache" {
  source = "../../modules/apache"

  name_prefix  = module.platform.name_prefix
  apache_count = var.apache_count
  domain       = var.apache_domain
  listen_port  = var.apache_listen_port
  tags         = module.platform.common_tags
}

module "lb" {
  source = "../../modules/lb"

  name_prefix  = module.platform.name_prefix
  lb_name      = var.lb_name
  backend_port = module.apache.listen_port
  tags         = module.platform.common_tags
}
