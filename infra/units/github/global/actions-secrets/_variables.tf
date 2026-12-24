# Doppler Service Account API token (viewer, all projects), the same one
# aws/global/secrets hands to External Secrets. Viewer is enough: this unit
# only reads the renovate project. Doppler secret name: ESO_DOPPLER_SA_TOKEN.
variable "eso_doppler_sa_token" {
  type      = string
  sensitive = true
}

# Repos (owner Fomiller) that get the Renovate App secrets. Set in
# terragrunt.hcl.
variable "repos" {
  type = list(string)
}
