include "root" {
  path = find_in_parent_folders("root.hcl")
}

inputs = {
  asset_name = "github-actions-sync"

  # Every repo whose Generate workflow calls gh-actions'
  # golden-generate.yaml, which requires RENOVATE_APP_ID and
  # RENOVATE_APP_PRIVATE_KEY. A new golden-files repo is one more line here.
  repos = [
    "blog",
    "fantasy-rpg",
    "flake-hub-example",
    "flake-hub-example-service",
    "flake-hub-example-service-2",
    "knowwhentoholdem",
  ]
}
