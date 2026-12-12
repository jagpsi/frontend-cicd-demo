# Simple Frontend CI/CD: GitHub Actions -> AWS

This repository is designed as a beginner-friendly CI/CD classroom demo.

## Architecture

```text
Developer
   |
   | git push main
   v
GitHub Repository
   |
   v
GitHub Actions
   |
   | OIDC (no long-lived AWS access keys)
   v
AWS IAM Role
   |
   +--> S3 private bucket  <-- CloudFront OAC
   |          ^
   |          |
   +----------+ deploy static files
   |
   +--> CloudFront invalidation
              |
              v
        HTTPS website URL
```

AWS resources created by Terraform:

- Private S3 bucket
- S3 encryption and public access block
- CloudFront distribution
- CloudFront Origin Access Control (OAC)
- S3 bucket policy allowing only the CloudFront distribution to read objects
- GitHub Actions OIDC provider (optional account-level resource)
- IAM role trusted only by the selected GitHub repo + branch
- Least-privilege deployment policy
- Optional GitHub Actions repository variables

## Prerequisites

Install:

```bash
terraform version
aws --version
git --version
```

Authenticate to AWS locally for the one-time infrastructure deployment:

```bash
aws configure
aws sts get-caller-identity
```

Your GitHub repository must already exist.

## 1. Configure Terraform

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:

```hcl
github_owner = "YOUR_GITHUB_USERNAME_OR_ORG"
github_repo  = "YOUR_REPOSITORY_NAME"
```

The default region is `eu-north-1`.

## 2. Create the AWS infrastructure

```bash
terraform fmt
terraform init
terraform validate
terraform plan
terraform apply
```

Type `yes` when prompted.

Show the outputs:

```bash
terraform output
```

Important outputs:

```bash
terraform output -raw github_actions_role_arn
terraform output -raw s3_bucket_name
terraform output -raw cloudfront_distribution_id
terraform output -raw cloudfront_url
```

## 3A. Easiest setup: create GitHub Actions variables with GitHub CLI

Install/authenticate GitHub CLI and run from the repository root:

```bash
gh auth login
```

Then use the explicit owner/repository values:

```bash
OWNER="YOUR_GITHUB_USERNAME_OR_ORG"
REPO="YOUR_REPOSITORY_NAME"

ROLE_ARN=$(terraform output -raw github_actions_role_arn)
BUCKET=$(terraform output -raw s3_bucket_name)
DIST_ID=$(terraform output -raw cloudfront_distribution_id)
SITE_URL=$(terraform output -raw cloudfront_url)

gh variable set AWS_REGION --repo "$OWNER/$REPO" --body "eu-north-1"
gh variable set AWS_ROLE_ARN --repo "$OWNER/$REPO" --body "$ROLE_ARN"
gh variable set S3_BUCKET --repo "$OWNER/$REPO" --body "$BUCKET"
gh variable set CLOUDFRONT_DISTRIBUTION_ID --repo "$OWNER/$REPO" --body "$DIST_ID"
gh variable set CLOUDFRONT_URL --repo "$OWNER/$REPO" --body "$SITE_URL"
```

No AWS access key or secret key is stored in GitHub.

## 3B. Optional: let Terraform create the GitHub variables

Create a GitHub token that can write repository Actions variables, then export it locally:

```bash
export GITHUB_TOKEN="YOUR_TOKEN"
```

In `terraform.tfvars` set:

```hcl
manage_github_actions_variables = true
```

Then:

```bash
terraform apply
```

## 4. First deployment

Push the project to your GitHub repository:

```bash
git add .
git commit -m "Add AWS frontend CI/CD demo"
git push origin main
```

Open:

```text
GitHub -> Repository -> Actions -> Deploy Frontend to AWS
```

The workflow will:

1. Check out the code.
2. Request a short-lived GitHub OIDC token.
3. Assume the Terraform-created AWS role.
4. Sync `frontend/` to S3.
5. Invalidate CloudFront.
6. Print the website URL.

## 5. Classroom change demo

Edit:

```text
frontend/index.html
```

For example change:

```html
<h1>Frontend CI/CD Demo - Version 2</h1>
```

Then:

```bash
git add frontend/index.html
git commit -m "Update homepage to version 2"
git push origin main
```

Show students the Actions workflow running, then refresh the CloudFront URL.

## 6. Common troubleshooting

### GitHub says it cannot assume the role

Check that these values exactly match the repository and branch:

```hcl
github_owner  = "..."
github_repo   = "..."
github_branch = "main"
```

The trust subject is visible with:

```bash
terraform output github_actions_subject
```

### OIDC provider already exists

There can be only one IAM OIDC provider for the GitHub token URL in an AWS account.

Find it:

```bash
aws iam list-open-id-connect-providers
```

Then set:

```hcl
create_github_oidc_provider       = false
existing_github_oidc_provider_arn = "arn:aws:iam::ACCOUNT_ID:oidc-provider/token.actions.githubusercontent.com"
```

### Website still shows the old version

The workflow already creates a CloudFront invalidation. You can also run:

```bash
aws cloudfront create-invalidation \
  --distribution-id YOUR_DISTRIBUTION_ID \
  --paths "/*"
```

### S3 returns AccessDenied directly

That is expected. The bucket is private. Students should access the site through the CloudFront URL.

## 7. Destroy the demo

From `terraform/`:

```bash
terraform destroy
```

Type `yes` when prompted.

If Terraform created the account-level GitHub OIDC provider and another project now depends on it, do not destroy that provider until you move ownership of it to shared/account-level Terraform.
