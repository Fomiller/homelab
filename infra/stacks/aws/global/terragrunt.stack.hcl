# aws units. iam_policies depends on both s3 and iam_roles; oidc depends on
# s3. secrets depends on cloudflare/tunnels — a cross-provider edge, so its
# autoinclude reads config_path from values.tunnels_path, which the parent
# stack (live/dev/terragrunt.stack.hcl) computes from stack.cloudflare.path
# and threads down (unit.*.path only resolves within this file's own scope).

locals {
  units_path = find_in_parent_folders("units")
}

unit "s3" {
  source                  = "${local.units_path}/aws/global/s3"
  path                    = "s3"
  no_dot_terragrunt_stack = true
}

unit "oidc" {
  source                  = "${local.units_path}/aws/global/oidc"
  path                    = "oidc"
  no_dot_terragrunt_stack = true

  autoinclude {
    dependency "s3" {
      config_path                             = unit.s3.path
      mock_outputs_merge_strategy_with_state   = "shallow"
      mock_outputs_allowed_terraform_commands  = ["validate", "plan", "apply", "destroy", "init"]
      mock_outputs = {
        s3_bucket_name_homelab_oidc                = "fomiller-MOCK-homelab-oidc"
        s3_object_id_homelab_openid_configuration = "MOCK-object"
      }
    }
    inputs = {
      s3_bucket_name_homelab_oidc                = dependency.s3.outputs.s3_bucket_name_homelab_oidc
      s3_object_id_homelab_openid_configuration = dependency.s3.outputs.s3_object_id_homelab_openid_configuration
    }
  }
}

unit "iam_roles" {
  source                  = "${local.units_path}/aws/global/iam/roles"
  path                    = "iam/roles"
  no_dot_terragrunt_stack = true

  autoinclude {
    dependency "s3" {
      config_path                            = unit.s3.path
      mock_outputs_merge_strategy_with_state  = "shallow"
      mock_outputs_allowed_terraform_commands = ["validate", "plan", "apply", "destroy", "init"]
      mock_outputs = {
        s3_bucket_name_homelab_oidc = "fomiller-MOCK-homelab-oidc"
      }
    }
    inputs = {
      s3_bucket_name_homelab_oidc = dependency.s3.outputs.s3_bucket_name_homelab_oidc
    }
  }
}

unit "iam_policies" {
  source                  = "${local.units_path}/aws/global/iam/policies"
  path                    = "iam/policies"
  no_dot_terragrunt_stack = true

  autoinclude {
    dependency "roles" {
      config_path                             = unit.iam_roles.path
      mock_outputs_merge_strategy_with_state   = "shallow"
      mock_outputs_allowed_terraform_commands  = ["validate", "plan", "apply", "destroy", "init"]
      mock_outputs = {
        iam_role_name_external_secrets = "FomillerExternalSecretsOperator"
        iam_role_name_doppler_operator = "FomillerDopplerOperator"
        iam_role_name_loki             = "FomillerLokiS3Access"
        iam_role_name_attic            = "FomillerAtticS3Access"
        iam_role_name_cnpg_backup      = "FomillerCnpgBackupS3Access"
        iam_role_name_directus         = "FomillerDirectusS3Access"
        iam_role_name_rex              = "FomillerRexS3Access"
      }
    }
    dependency "s3" {
      config_path                             = unit.s3.path
      mock_outputs_merge_strategy_with_state   = "shallow"
      mock_outputs_allowed_terraform_commands  = ["validate", "plan", "apply", "destroy", "init"]
      mock_outputs = {
        s3_bucket_name_loki_chunks = "fomiller-MOCK-homelab-loki-chunks"
        s3_bucket_name_loki_ruler  = "fomiller-MOCK-homelab-loki-ruler"
        s3_bucket_name_loki_admin  = "fomiller-MOCK-homelab-loki-admin"
        s3_bucket_name_attic        = "fomiller-MOCK-homelab-attic"
        s3_bucket_name_cnpg_backups = "fomiller-MOCK-homelab-cnpg-backups"
        s3_bucket_name_directus_uploads = "fomiller-MOCK-homelab-directus-uploads"
        s3_bucket_name_claude_memory    = "fomiller-MOCK-homelab-claude-memory"
        s3_bucket_name_sccache          = "fomiller-MOCK-homelab-sccache"
      }
    }
    inputs = {
      iam_role_name_external_secrets = dependency.roles.outputs.iam_role_name_external_secrets
      iam_role_name_doppler_operator = dependency.roles.outputs.iam_role_name_doppler_operator
      iam_role_name_loki             = dependency.roles.outputs.iam_role_name_loki
      iam_role_name_attic            = dependency.roles.outputs.iam_role_name_attic
      s3_bucket_name_loki_chunks     = dependency.s3.outputs.s3_bucket_name_loki_chunks
      s3_bucket_name_loki_ruler      = dependency.s3.outputs.s3_bucket_name_loki_ruler
      s3_bucket_name_loki_admin      = dependency.s3.outputs.s3_bucket_name_loki_admin
      s3_bucket_name_attic           = dependency.s3.outputs.s3_bucket_name_attic
      iam_role_name_cnpg_backup      = dependency.roles.outputs.iam_role_name_cnpg_backup
      s3_bucket_name_cnpg_backups    = dependency.s3.outputs.s3_bucket_name_cnpg_backups
      iam_role_name_directus         = dependency.roles.outputs.iam_role_name_directus
      s3_bucket_name_directus_uploads = dependency.s3.outputs.s3_bucket_name_directus_uploads
      iam_role_name_rex              = dependency.roles.outputs.iam_role_name_rex
      s3_bucket_name_claude_memory   = dependency.s3.outputs.s3_bucket_name_claude_memory
      s3_bucket_name_sccache         = dependency.s3.outputs.s3_bucket_name_sccache
    }
  }
}

unit "ses" {
  source                  = "${local.units_path}/aws/global/ses"
  path                    = "ses"
  no_dot_terragrunt_stack = true
}

unit "secrets" {
  source                  = "${local.units_path}/aws/global/secrets"
  path                    = "secrets"
  no_dot_terragrunt_stack = true

  autoinclude {
    # Cross-provider: tunnels_path comes from the parent stack's `values`
    # (computed as stack.cloudflare.path + "/tunnels").
    dependency "tunnels" {
      config_path                             = values.tunnels_path
      mock_outputs_merge_strategy_with_state   = "shallow"
      mock_outputs_allowed_terraform_commands  = ["validate", "plan", "apply", "destroy", "init"]
      mock_outputs = {
        tunnel_token = "MOCK-tunnel-token"
      }
    }
    inputs = {
      tunnel_token = dependency.tunnels.outputs.tunnel_token
    }
  }
}
