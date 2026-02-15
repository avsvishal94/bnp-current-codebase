################################################################################
# Apache Web Server Module — flat variables
################################################################################

variable "name_prefix" {
  description = "Naming prefix from platform layer"
  type        = string
}

variable "apache_count" {
  description = "Number of Apache instances"
  type        = number
  default     = 1

  validation {
    condition     = var.apache_count >= 1 && var.apache_count <= 10
    error_message = "Apache count must be between 1 and 10."
  }
}

variable "domain" {
  description = "Domain name for the Apache virtual host"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]+\\.[a-z]{2,}$", var.domain))
    error_message = "Domain must be a valid FQDN."
  }
}

variable "listen_port" {
  description = "Port Apache listens on"
  type        = number
  default     = 443
}

variable "tags" {
  description = "Common tags from platform layer"
  type        = map(string)
  default     = {}
}
