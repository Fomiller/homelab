# doppler units. github-actions-sync has no dependencies on the other
# stacks: it only manages Doppler objects.

locals {
  units_path = find_in_parent_folders("units")
}

unit "github-actions-sync" {
  source                  = "${local.units_path}/doppler/global/github-actions-sync"
  path                    = "github-actions-sync"
  no_dot_terragrunt_stack = true
}
