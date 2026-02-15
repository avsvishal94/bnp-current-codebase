resource "cibcloud_avi_lb_iv2" "lb" {
  name         = "${var.name_prefix}-${var.lb_name}"
  backend_port = var.backend_port
}
