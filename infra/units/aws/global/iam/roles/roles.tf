resource "aws_iam_role" "doppler_operator" {
  name               = "${title(var.namespace)}DopplerOperator"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "lambda.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_role" "external_secrets_irsa" {
  name               = "${title(var.namespace)}ExternalSecretsOperator"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRoleWithWebIdentity"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Federated = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com"
        }
        Condition = {
          StringEquals = {
            "${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com:aud": "sts.amazonaws.com",
            "${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com:sub": "system:serviceaccount:external-secrets:external-secrets"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role" "attic_irsa" {
  name               = "${title(var.namespace)}AtticS3Access"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRoleWithWebIdentity"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Federated = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com"
        }
        Condition = {
          StringEquals = {
            "${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com:aud": "sts.amazonaws.com",
            "${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com:sub": "system:serviceaccount:attic:attic"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role" "loki_irsa" {
  name               = "${title(var.namespace)}LokiS3Access"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRoleWithWebIdentity"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Federated = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com"
        }
        Condition = {
          StringEquals = {
            "${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com:aud": "sts.amazonaws.com",
            "${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com:sub": "system:serviceaccount:monitoring:loki"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role" "directus_irsa" {
  name               = "${title(var.namespace)}DirectusS3Access"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRoleWithWebIdentity"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Federated = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com"
        }
        Condition = {
          StringEquals = {
            "${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com:aud": "sts.amazonaws.com",
            "${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com:sub": "system:serviceaccount:directus:directus"
          }
        }
      }
    ]
  })
}

# Shared by every CNPG cluster's barman-cloud sidecar — one entry per
# cluster. CNPG names the ServiceAccount after the cluster, so renaming a
# cluster breaks its backups until the sub below follows.
resource "aws_iam_role" "cnpg_backup_irsa" {
  name               = "${title(var.namespace)}CnpgBackupS3Access"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRoleWithWebIdentity"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Federated = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com"
        }
        Condition = {
          StringEquals = {
            "${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com:aud": "sts.amazonaws.com",
            "${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com:sub": [
              "system:serviceaccount:attic:attic-db-cnpg",
              "system:serviceaccount:directus:directus-db-cnpg",
              "system:serviceaccount:fantasy-rpg:fantasy-rpg-db",
              # The restore Cluster from fantasy-rpg's persistence runbook.
              "system:serviceaccount:fantasy-rpg:fantasy-rpg-db-restore",
            ]
          }
        }
      }
    ]
  })
}

resource "aws_iam_role" "rex_irsa" {
  name               = "${title(var.namespace)}RexS3Access"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRoleWithWebIdentity"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Federated = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com"
        }
        Condition = {
          StringEquals = {
            "${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com:aud": "sts.amazonaws.com",
            "${var.s3_bucket_name_homelab_oidc}.s3.${data.aws_region.current.region}.amazonaws.com:sub": "system:serviceaccount:rex:rex"
          }
        }
      }
    ]
  })
}
