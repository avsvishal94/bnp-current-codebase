################################################################################
# Platform-level variables — injected by Jenkins, never edited manually
################################################################################

variable "ecosystem" {
  description = "CIB ecosystem identifier (e.g. PB-GLOBALPRIMEDB)"
  type        = string

  validation {
    condition     = can(regex("^[A-Z]{2,4}-[A-Z0-9]+$", var.ecosystem))
    error_message = "Ecosystem must match pattern XX-YYYYYY (e.g. PB-GLOBALPRIMEDB)."
  }
}

variable "env" {
  description = "Target environment"
  type        = string

  validation {
    condition     = contains(["dev", "stg", "prod", "dr"], var.env)
    error_message = "Environment must be one of: dev, stg, prod, dr."
  }
}

variable "region" {
  description = "CIB region code"
  type        = string

  validation {
    condition     = contains(["AMER", "EMEA", "APAC"], var.region)
    error_message = "Region must be one of: AMER, EMEA, APAC."
  }
}

variable "country" {
  description = "ISO 3166-1 alpha-2 country code"
  type        = string

  validation {
    condition     = can(regex("^[A-Z]{2}$", var.country))
    error_message = "Country must be a 2-letter ISO code (e.g. US, GB, SG)."
  }
}

variable "owner_uid" {
  description = "Owner UID for resource tagging and RBAC"
  type        = string

  validation {
    condition     = can(regex("^[A-Z][0-9]{5}$", var.owner_uid))
    error_message = "Owner UID must match pattern X99999 (e.g. H29951)."
  }
}

variable "app_name" {
  description = "Application / service name for naming and state isolation"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.app_name))
    error_message = "App name must be lowercase alphanumeric with hyphens, 2-31 chars."
  }
}

variable "cost_center" {
  description = "Cost center for chargeback"
  type        = string
  default     = ""
}
