locals {
  # Standard naming prefix used by all resources
  name_prefix = "${var.ecosystem}-${var.env}-${var.app_name}"

  # Standard tags applied to every resource
  common_tags = {
    ecosystem   = var.ecosystem
    environment = var.env
    region      = var.region
    country     = var.country
    owner       = var.owner_uid
    app_name    = var.app_name
    cost_center = var.cost_center
    managed_by  = "terraform"
  }
}
