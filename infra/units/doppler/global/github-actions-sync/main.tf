# Pushes the Renovate App credentials to every golden-files repo (FOM-273).
# Fomiller is a user account, so there are no org-level secrets to share;
# each repo gets its own Doppler sync.
#
# Source of truth stays Doppler project "renovate", config "dev", which the
# homelab Renovate CronJob reads (k8s/apps/renovate). A sync pushes every
# secret in its config, so the syncs use a separate "ci" config
# holding only the two values, as references to dev. Rotating the key in dev
# updates the reference, and Doppler pushes the new value to every repo at
# once. No apply needed.

locals {
  project = "renovate"

  # GitHub secret name => secret in renovate/dev. The key is named
  # differently in dev because Renovate treats any RENOVATE_* env var as its
  # own option (see k8s/apps/renovate/external-secrets.yaml).
  secret_sources = {
    RENOVATE_APP_ID          = "RENOVATE_APP_ID"
    RENOVATE_APP_PRIVATE_KEY = "RENOVATE_PRIVATE_KEY"
  }
}

# Creating the environment also creates its root config, named after the
# slug.
resource "doppler_environment" "ci" {
  project = local.project
  slug    = "ci"
  name    = "CI (GitHub Actions)"
}

resource "doppler_secret" "renovate" {
  for_each = local.secret_sources

  project = local.project
  config  = doppler_environment.ci.slug
  name    = each.key
  # A Doppler cross-config reference ($$ escapes Terraform interpolation).
  value = "$${dev.${each.value}}"
}

resource "doppler_secrets_sync_github_actions" "renovate" {
  for_each = toset(var.repos)

  integration = var.doppler_github_integration_slug
  project     = local.project
  config      = doppler_environment.ci.slug
  sync_target = "repo"
  repo_name   = each.value

  # Removing a repo from the list leaves its secrets in place.
  delete_behavior = "leave_in_target"

  depends_on = [doppler_secret.renovate]
}
