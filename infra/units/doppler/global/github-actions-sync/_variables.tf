# Doppler token that can create environments, secrets and syncs in the
# renovate project (a service account with write access there). The ESO
# viewer token can't. Doppler secret name: DOPPLER_ADMIN_TOKEN.
variable "doppler_admin_token" {
  type      = string
  sensitive = true
}

# Slug of the Doppler GitHub integration. It is created once in the Doppler
# dashboard (Syncs > GitHub, installing Doppler's GitHub App on all Fomiller
# repos); the provider has no resource for it. Doppler secret name:
# DOPPLER_GITHUB_INTEGRATION_SLUG.
variable "doppler_github_integration_slug" {
  type = string
}

# Repos (owner Fomiller) that get the Renovate App secrets. Set in
# terragrunt.hcl.
variable "repos" {
  type = list(string)
}
