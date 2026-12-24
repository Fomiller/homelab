# github units. actions-secrets has no dependencies on the other stacks: it
# reads Doppler and writes GitHub Actions secrets.

locals {
  units_path = find_in_parent_folders("units")
}

unit "actions-secrets" {
  source                  = "${local.units_path}/github/global/actions-secrets"
  path                    = "actions-secrets"
  no_dot_terragrunt_stack = true
}
