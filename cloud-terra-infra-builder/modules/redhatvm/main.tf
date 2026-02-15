resource "cibcloud_redhat_vmware_iv2" "vm" {
  count = var.vm_count

  name           = "${var.name_prefix}-${var.vm_name}-${format("%02d", count.index)}"
  cpu            = var.cpu
  ram            = var.ram
  os_version     = var.os_version
  site           = var.site
  timezone       = var.timezone
  data_disk_size = var.data_disk_size
}
