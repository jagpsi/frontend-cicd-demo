output "s3_bucket_name" {
  value = aws_s3_bucket.site.bucket
}

output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.site.id
}

output "cloudfront_url" {
  value = "https://${aws_cloudfront_distribution.site.domain_name}"
}

output "github_actions_role_arn" {
  value = aws_iam_role.github_deploy.arn
}

output "github_actions_subject" {
  value = local.github_subject
}
