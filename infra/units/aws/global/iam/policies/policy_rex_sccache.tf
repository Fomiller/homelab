data "aws_iam_policy_document" "rex_sccache_s3" {
  statement {
    sid    = "AllowRexListSccacheBucket"
    effect = "Allow"

    actions = [
      "s3:ListBucket",
    ]

    resources = [
      "arn:aws:s3:::${var.s3_bucket_name_sccache}",
    ]
  }

  statement {
    sid    = "AllowRexReadWriteSccacheObjects"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject",
    ]

    resources = [
      "arn:aws:s3:::${var.s3_bucket_name_sccache}/*",
    ]
  }
}

resource "aws_iam_policy" "rex_sccache_s3" {
  name   = "${title(var.namespace)}RexSccacheS3Access"
  policy = data.aws_iam_policy_document.rex_sccache_s3.json
}
