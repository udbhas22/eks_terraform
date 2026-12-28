provider "aws" {
  region = var.region

  # Tags every AWS resource Terraform creates - handy for cost reports
  default_tags {
    tags = {
      Project     = var.project
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

# Helm talks to the cluster this same configuration creates.
# It authenticates with a short-lived token from `aws eks get-token`,
# so the AWS CLI v2 must be installed where you run terraform.
provider "helm" {
  kubernetes = {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_ca_certificate)
    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_name, "--region", var.region]
    }
  }
}
