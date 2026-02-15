################################################################################
# AVI Load Balancer Module — flat variables
################################################################################

variable "name_prefix" {
  description = "Naming prefix from platform layer"
  type        = string
}

variable "lb_name" {
  description = "Load balancer name suffix"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.lb_name))
    error_message = "LB name must be lowercase alphanumeric with hyphens."
  }
}

variable "backend_port" {
  description = "Port on which backend instances listen"
  type        = number

  validation {
    condition     = var.backend_port >= 1 && var.backend_port <= 65535
    error_message = "Backend port must be between 1 and 65535."
  }
}

variable "tags" {
  description = "Common tags from platform layer"
  type        = map(string)
  default     = {}
}
