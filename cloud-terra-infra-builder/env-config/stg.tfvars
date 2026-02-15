ecosystem = "PB-GLOBALPRIMEDB"
env       = "stg"
region    = "AMER"
country   = "US"
owner_uid = "H29951"

vm_config = {
  name           = "stgvm"
  cpu            = 4
  ram            = 8
  count          = 2
  os_version     = 9
  site           = "NWK"
  timezone       = "America/New_York"
  data_disk_size = 80
}

apache_count = 2
domain       = "stg.example.com"
