################################################################################
# Naming Convention Validation
#
# Import this in stacks that need naming enforcement.
# Uses check blocks (Terraform 1.5+) for non-blocking validation.
################################################################################

check "naming_convention" {
  assert {
    condition     = can(regex("^[A-Z]{2,4}-[A-Z0-9]+-[a-z]+-[a-z0-9-]+-", var.ecosystem))
    error_message = "Resource names must follow: <ECOSYSTEM>-<ENV>-<APP_NAME>-<resource> pattern."
  }
}
