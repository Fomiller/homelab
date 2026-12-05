data "aws_iam_policy_document" "rex_claude_memory_s3" {
  statement {
    sid    = "AllowRexListClaudeMemoryBucket"
    effect = "Allow"

    actions = [
      "s3:ListBucket",
    ]

    resources = [
      "arn:aws:s3:::${var.s3_bucket_name_claude_memory}",
    ]
  }

  statement {
    sid    = "AllowRexReadWriteClaudeMemoryObjects"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
    ]

    resources = [
      "arn:aws:s3:::${var.s3_bucket_name_claude_memory}/*",
    ]
  }
}

resource "aws_iam_policy" "rex_claude_memory_s3" {
  name   = "${title(var.namespace)}RexClaudeMemoryS3Access"
  policy = data.aws_iam_policy_document.rex_claude_memory_s3.json
}
