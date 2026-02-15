variable "ecosystem" {}
variable "env" {}
variable "region" {}
variable "country" {}
variable "owner_uid" {}

provider "cibcloud" {
  ecosystem = var.ecosystem
  env       = var.env
  region    = var.region
  country   = var.country
  owner_uid = var.owner_uid
}
