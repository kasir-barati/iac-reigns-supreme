# ---------------------------------------------------------------------------
# GitHub Actions OIDC provider.
# Allows any workflow in kasir-barati/iac-reigns-supreme to exchange its
# short-lived OIDC token for AWS credentials — no long-lived access keys.
# ---------------------------------------------------------------------------
resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

data "aws_iam_policy_document" "github_actions_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_owner}/${var.github_repo}:*"]
    }
  }
}

resource "aws_iam_role" "github_actions" {
  name               = "github-actions-iac-reigns-supreme"
  assume_role_policy = data.aws_iam_policy_document.github_actions_assume.json
  description        = "Role assumed by GitHub Actions in kasir-barati/iac-reigns-supreme via OIDC."
}

# ---------------------------------------------------------------------------
# Permissions.
# For this demo we attach AdministratorAccess so every feature branch can
# create anything it needs (EC2, ECR, IAM, S3, SageMaker, SSM, ...).
# In production this must be scoped down. See .github/docs/02-aws-setup.md.
# ---------------------------------------------------------------------------
resource "aws_iam_role_policy_attachment" "github_actions_admin" {
  role       = aws_iam_role.github_actions.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
