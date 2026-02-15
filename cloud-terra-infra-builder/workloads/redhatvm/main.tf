resource "cibcloud_redhat_vmware_iv2" "vm" {
  count = var.vm_config.count

  name           = "${var.vm_config.name}-${count.index}"
  cpu            = var.vm_config.cpu
  ram            = var.vm_config.ram
  os_version     = var.vm_config.os_version
  site           = var.vm_config.site
  timezone       = var.vm_config.timezone
  data_disk_size = var.vm_config.data_disk_size
}
