################################################################################
# Stack variables — every value injected by Jenkins-generated tfvars
# NO defaults here for platform vars (forces explicit configuration)
# Workload vars have safe defaults for self-service use
################################################################################

# ---- Platform (required, no defaults) ----

variable "ecosystem" {
  type = string
}

variable "env" {
  type = string
}

variable "region" {
  type = string
}

variable "country" {
  type = string
}

variable "owner_uid" {
  type = string
}

variable "app_name" {
  type = string
}

variable "cost_center" {
  type    = string
  default = ""
}

# ---- RedHat VM ----

variable "vm_name" {
  type    = string
  default = "app"
}

variable "vm_count" {
  type    = number
  default = 1
}

variable "vm_cpu" {
  type    = number
  default = 2
}

variable "vm_ram" {
  type    = number
  default = 4
}

variable "vm_os_version" {
  type    = number
  default = 9
}

variable "vm_site" {
  type    = string
  default = "NWK"
}

variable "vm_timezone" {
  type    = string
  default = "America/New_York"
}

variable "vm_data_disk_size" {
  type    = number
  default = 50
}

# ---- Apache ----

variable "apache_count" {
  type    = number
  default = 1
}

variable "apache_domain" {
  type    = string
  default = "app.internal.cib.echonet"
}

variable "apache_listen_port" {
  type    = number
  default = 443
}

# ---- Load Balancer ----

variable "lb_name" {
  type    = string
  default = "web-lb"
}
