resource "aws_s3_bucket" "claude_memory" {
  bucket = "${var.namespace}-${var.environment}-${var.app_prefix}-claude-memory"

  tags = {
    Owner       = "Forrest Miller"
    Email       = "forrestmillerj@gmail.com"
    Environment = var.environment
  }
}

resource "aws_s3_bucket_public_access_block" "claude_memory" {
  bucket = aws_s3_bucket.claude_memory.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "claude_memory" {
  bucket = aws_s3_bucket.claude_memory.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Two machines push the same files, last write wins. Old versions are the
# only way back from a lost edit, so they must outlive a few weeks of drift.
resource "aws_s3_bucket_lifecycle_configuration" "claude_memory" {
  bucket = aws_s3_bucket.claude_memory.id

  rule {
    id     = "expire-noncurrent-versions"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = 90
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}
