################################################################################
# Guardrail Policies
#
# Terraform 1.5+ check blocks for policy-as-code enforcement.
# These run during plan but do NOT block apply (warnings only).
# Hard enforcement is done in validate-plan.sh.
################################################################################

variable "env" {
  type    = string
  default = ""
}

variable "vm_cpu" {
  type    = number
  default = 2
}

variable "vm_ram" {
  type    = number
  default = 4
}

variable "vm_count" {
  type    = number
  default = 1
}

# Prevent over-provisioning in non-prod
check "dev_resource_limits" {
  assert {
    condition     = !(var.env == "dev" && var.vm_cpu > 8)
    error_message = "DEV environments should not exceed 8 vCPUs per VM."
  }
}

check "dev_vm_count_limit" {
  assert {
    condition     = !(var.env == "dev" && var.vm_count > 3)
    error_message = "DEV environments should not exceed 3 VMs."
  }
}

check "ram_cpu_ratio" {
  assert {
    condition     = var.vm_ram >= var.vm_cpu
    error_message = "RAM (GB) should be >= CPU count. Current: ${var.vm_ram}GB RAM, ${var.vm_cpu} CPUs."
  }
}
