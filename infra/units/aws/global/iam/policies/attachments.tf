resource "aws_iam_role_policy_attachment" "external_secrets_attachment" {
  policy_arn = aws_iam_policy.external_secrets.arn
  role       = var.iam_role_name_external_secrets
}

resource "aws_iam_role_policy_attachment" "attic_attachment" {
  policy_arn = aws_iam_policy.attic_s3.arn
  role       = var.iam_role_name_attic
}

resource "aws_iam_role_policy_attachment" "cnpg_backup_attachment" {
  policy_arn = aws_iam_policy.cnpg_backup_s3.arn
  role       = var.iam_role_name_cnpg_backup
}

resource "aws_iam_role_policy_attachment" "directus_attachment" {
  policy_arn = aws_iam_policy.directus_s3.arn
  role       = var.iam_role_name_directus
}

resource "aws_iam_role_policy_attachment" "loki_attachment" {
  policy_arn = aws_iam_policy.loki_s3.arn
  role       = var.iam_role_name_loki
}

resource "aws_iam_role_policy_attachment" "rex_claude_memory_attachment" {
  policy_arn = aws_iam_policy.rex_claude_memory_s3.arn
  role       = var.iam_role_name_rex
}

resource "aws_iam_role_policy_attachment" "rex_sccache_attachment" {
  policy_arn = aws_iam_policy.rex_sccache_s3.arn
  role       = var.iam_role_name_rex
}
