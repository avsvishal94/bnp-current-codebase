ecosystem = "PB-GLOBALPRIMEDB"
env       = "prod"
region    = "AMER"
country   = "US"
owner_uid = "H29951"

vm_config = {
  name           = "prodvm"
  cpu            = 8
  ram            = 16
  count          = 3
  os_version     = 9
  site           = "NWK"
  timezone       = "America/New_York"
  data_disk_size = 100
}

apache_count = 3
domain       = "prod.example.com"
