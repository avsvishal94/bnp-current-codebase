module "platform" {
  source = "../../platform"
}

module "vm" {
  source    = "../../workloads/redhatvm"
  vm_config = var.vm_config
}

module "apache" {
  source       = "../../workloads/apache"
  apache_count = var.apache_count
  domain       = var.domain
}
