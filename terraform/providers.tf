provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = var.project_name
      ManagedBy = "Terraform"
    }
  }
}

# Only used when manage_github_actions_variables = true.
# Authentication is read from the GITHUB_TOKEN environment variable.
provider "github" {
  owner = var.github_owner
}
