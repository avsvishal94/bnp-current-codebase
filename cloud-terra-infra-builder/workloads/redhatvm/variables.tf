variable "vm_config" {
  type = object({
    name           = string
    cpu            = number
    ram            = number
    count          = number
    os_version     = number
    site           = string
    timezone       = string
    data_disk_size = number
  })
}
