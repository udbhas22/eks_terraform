# Remote state in S3 with native locking (no DynamoDB table needed).
# Values come from backend.hcl so the same code works for every environment:
#   terraform init -backend-config=backend.hcl
# Create the bucket once with ../../bootstrap first.
terraform {
  backend "s3" {
    key          = "eks/dev/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}
