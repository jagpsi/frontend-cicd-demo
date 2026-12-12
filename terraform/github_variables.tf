# Optional: let Terraform configure the non-secret repository variables used by the workflow.
# Set manage_github_actions_variables = true and export GITHUB_TOKEN before terraform apply.

resource "github_actions_variable" "aws_region" {
  count         = var.manage_github_actions_variables ? 1 : 0
  repository    = var.github_repo
  variable_name = "AWS_REGION"
  value         = var.aws_region
}

resource "github_actions_variable" "aws_role_arn" {
  count         = var.manage_github_actions_variables ? 1 : 0
  repository    = var.github_repo
  variable_name = "AWS_ROLE_ARN"
  value         = aws_iam_role.github_deploy.arn
}

resource "github_actions_variable" "s3_bucket" {
  count         = var.manage_github_actions_variables ? 1 : 0
  repository    = var.github_repo
  variable_name = "S3_BUCKET"
  value         = aws_s3_bucket.site.bucket
}

resource "github_actions_variable" "cloudfront_distribution_id" {
  count         = var.manage_github_actions_variables ? 1 : 0
  repository    = var.github_repo
  variable_name = "CLOUDFRONT_DISTRIBUTION_ID"
  value         = aws_cloudfront_distribution.site.id
}

resource "github_actions_variable" "cloudfront_url" {
  count         = var.manage_github_actions_variables ? 1 : 0
  repository    = var.github_repo
  variable_name = "CLOUDFRONT_URL"
  value         = "https://${aws_cloudfront_distribution.site.domain_name}"
}
