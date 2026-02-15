resource "cibcloud_apache_web_iv2" "apache" {
  count  = var.apache_count
  domain = var.domain
}
