################################################################################
# RedHat VM Module — flat variables, no complex objects from Jenkins
################################################################################

variable "name_prefix" {
  description = "Naming prefix from platform layer"
  type        = string
}

variable "vm_name" {
  description = "Base name for the VM instances"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.vm_name))
    error_message = "VM name must be lowercase alphanumeric with hyphens."
  }
}

variable "vm_count" {
  description = "Number of VM instances to create"
  type        = number
  default     = 1

  validation {
    condition     = var.vm_count >= 1 && var.vm_count <= 20
    error_message = "VM count must be between 1 and 20."
  }
}

variable "cpu" {
  description = "Number of vCPUs per VM"
  type        = number
  default     = 2

  validation {
    condition     = contains([2, 4, 8, 16, 32], var.cpu)
    error_message = "CPU must be one of: 2, 4, 8, 16, 32."
  }
}

variable "ram" {
  description = "RAM in GB per VM"
  type        = number
  default     = 4

  validation {
    condition     = contains([4, 8, 16, 32, 64, 128], var.ram)
    error_message = "RAM must be one of: 4, 8, 16, 32, 64, 128."
  }
}

variable "os_version" {
  description = "RHEL OS major version"
  type        = number
  default     = 9

  validation {
    condition     = contains([8, 9], var.os_version)
    error_message = "OS version must be 8 or 9."
  }
}

variable "site" {
  description = "Datacenter site code"
  type        = string
  default     = "NWK"

  validation {
    condition     = contains(["NWK", "JC2", "LDN", "SGP", "HKG", "TYO"], var.site)
    error_message = "Site must be a valid datacenter code."
  }
}

variable "timezone" {
  description = "System timezone for the VM"
  type        = string
  default     = "America/New_York"
}

variable "data_disk_size" {
  description = "Data disk size in GB"
  type        = number
  default     = 50

  validation {
    condition     = var.data_disk_size >= 20 && var.data_disk_size <= 2000
    error_message = "Data disk size must be between 20 and 2000 GB."
  }
}

variable "tags" {
  description = "Common tags from platform layer"
  type        = map(string)
  default     = {}
}
