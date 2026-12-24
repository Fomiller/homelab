# Keeps the Renovate App credentials in sync on every golden-files repo
# (FOM-273). Fomiller is a user account, so there are no org-level secrets
# to share; each repo needs its own copy.
#
# Source of truth is Doppler project "renovate", config "dev", the same
# values the homelab Renovate CronJob reads (k8s/apps/renovate). Rotating the
# key there reaches every repo on the next apply: a push to main through
# deploy-infra.yaml, or the daily sync-renovate-secrets.yaml run.

provider "doppler" {
  doppler_token = var.eso_doppler_sa_token
}

data "doppler_secrets" "renovate" {
  project = "renovate"
  config  = "dev"
}

locals {
  renovate = data.doppler_secrets.renovate.map

  # GitHub secret name => Doppler secret name. The key has a different name
  # in Doppler because Renovate treats any RENOVATE_* env var as its own
  # option, and RENOVATE_PRIVATE_KEY is the name the cluster already uses.
  secret_sources = {
    RENOVATE_APP_ID          = "RENOVATE_APP_ID"
    RENOVATE_APP_PRIVATE_KEY = "RENOVATE_PRIVATE_KEY"
  }

  repo_secrets = {
    for pair in setproduct(var.repos, keys(local.secret_sources)) :
    "${pair[0]}/${pair[1]}" => {
      repository  = pair[0]
      secret_name = pair[1]
    }
  }
}

# Authenticates as fomiller-renovate-bot itself, which is installed on every
# Fomiller repo, so a new repo needs no new credential. The app needs the
# repository permission "Secrets: Read and write" for this to work.
provider "github" {
  owner = "Fomiller"

  app_auth {
    id              = local.renovate["RENOVATE_APP_ID"]
    installation_id = local.renovate["RENOVATE_INSTALLATION_ID"]
    pem_file        = local.renovate["RENOVATE_PRIVATE_KEY"]
  }
}

resource "github_actions_secret" "renovate" {
  for_each = local.repo_secrets

  repository  = each.value.repository
  secret_name = each.value.secret_name
  value       = local.renovate[local.secret_sources[each.value.secret_name]]
}
