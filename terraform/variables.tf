variable "project_name" {
  description = "Short lowercase name used in AWS resource names."
  type        = string
  default     = "frontend-cicd-demo"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "project_name may contain only lowercase letters, numbers, and hyphens."
  }
}

variable "aws_region" {
  description = "AWS region for the S3 bucket and deployment workflow."
  type        = string
  default     = "eu-north-1"
}

variable "github_owner" {
  description = "GitHub user or organization that owns the repository."
  type        = string
}

variable "github_repo" {
  description = "Existing GitHub repository name, without the owner prefix."
  type        = string
}

variable "github_branch" {
  description = "Branch allowed to assume the AWS deployment role."
  type        = string
  default     = "main"
}

variable "create_github_oidc_provider" {
  description = "Create the account-level GitHub Actions OIDC provider. Set false if it already exists in this AWS account."
  type        = bool
  default     = true
}

variable "existing_github_oidc_provider_arn" {
  description = "Existing GitHub OIDC provider ARN when create_github_oidc_provider is false."
  type        = string
  default     = ""
}

variable "manage_github_actions_variables" {
  description = "If true, Terraform writes the AWS deployment values into GitHub Actions repository variables. Requires GITHUB_TOKEN with repo write access."
  type        = bool
  default     = false
}
