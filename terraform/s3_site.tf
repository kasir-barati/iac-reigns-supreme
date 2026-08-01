resource "aws_s3_bucket" "site" {
  bucket        = var.bucket_name
  force_destroy = true
}

# S3 Static Website Hosting endpoint.
resource "aws_s3_bucket_website_configuration" "site" {
  bucket = aws_s3_bucket.site.id

  index_document {
    suffix = "index.html"
  }

  # Client-side routing (React Router). When someone visits /about directly
  # S3 returns 404 for that key — we redirect to index.html so React can
  # take over. Same trick as SPA hosting on GitHub Pages.
  error_document {
    key = "index.html"
  }
}

# Static website hosting requires the bucket to allow public reads,
# so we explicitly relax the account-level defaults for this bucket.
resource "aws_s3_bucket_public_access_block" "site" {
  bucket = aws_s3_bucket.site.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

data "aws_iam_policy_document" "site_public_read" {
  statement {
    sid       = "PublicRead"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.site.arn}/*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }
  }
}

resource "aws_s3_bucket_policy" "site" {
  bucket = aws_s3_bucket.site.id
  policy = data.aws_iam_policy_document.site_public_read.json

  # The public-access-block must be relaxed first, otherwise this policy
  # would be blocked by BlockPublicPolicy.
  depends_on = [aws_s3_bucket_public_access_block.site]
}
