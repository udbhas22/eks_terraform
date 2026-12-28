# -----------------------------------------------------------------------------
# eks: control plane, access entries, and the add-ons that must exist BEFORE
# nodes join (networking + pod identity). Console equivalent: Phase 3.
# -----------------------------------------------------------------------------

# Optional KMS key for envelope encryption of Kubernetes Secrets in etcd
resource "aws_kms_key" "secrets" {
  count = var.enable_secrets_encryption ? 1 : 0

  description             = "${var.cluster_name} EKS secrets encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true
}

resource "aws_kms_alias" "secrets" {
  count         = var.enable_secrets_encryption ? 1 : 0
  name          = "alias/${var.cluster_name}-eks-secrets"
  target_key_id = aws_kms_key.secrets[0].key_id
}

resource "aws_eks_cluster" "this" {
  name     = var.cluster_name
  version  = var.kubernetes_version
  role_arn = var.cluster_role_arn

  # We install vpc-cni / kube-proxy / coredns ourselves as *managed* add-ons
  # below, so Terraform owns their versions. (Console installs them for you.)
  bootstrap_self_managed_addons = false

  vpc_config {
    subnet_ids              = var.subnet_ids # private subnets: control-plane ENIs land here
    endpoint_private_access = true           # nodes reach the API inside the VPC
    endpoint_public_access  = var.endpoint_public_access
    public_access_cidrs     = var.endpoint_public_access ? var.public_access_cidrs : null
  }

  # Modern auth: IAM access entries (not the old aws-auth ConfigMap)
  access_config {
    authentication_mode                         = "API"
    bootstrap_cluster_creator_admin_permissions = true # whoever runs terraform = cluster-admin
  }

  # STANDARD = no extended-support surcharge; you must upgrade within ~14 months
  upgrade_policy {
    support_type = var.support_type
  }

  enabled_cluster_log_types = var.control_plane_log_types

  dynamic "encryption_config" {
    for_each = var.enable_secrets_encryption ? [1] : []
    content {
      resources = ["secrets"]
      provider {
        key_arn = aws_kms_key.secrets[0].arn
      }
    }
  }
}

# ---------------- Extra cluster admins (teammates, CI role, SSO role) ---------
resource "aws_eks_access_entry" "admins" {
  for_each      = toset(var.cluster_admin_arns)
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = each.value
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "admins" {
  for_each      = toset(var.cluster_admin_arns)
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = each.value
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [aws_eks_access_entry.admins]
}

# ---------------- Add-ons needed before nodes can become Ready -----------------
locals {
  pre_compute_addons = toset(["vpc-cni", "kube-proxy", "eks-pod-identity-agent"])
}

data "aws_eks_addon_version" "pre" {
  for_each           = local.pre_compute_addons
  addon_name         = each.value
  kubernetes_version = aws_eks_cluster.this.version
  most_recent        = true
}

resource "aws_eks_addon" "pre" {
  for_each = local.pre_compute_addons

  cluster_name                = aws_eks_cluster.this.name
  addon_name                  = each.value
  addon_version               = data.aws_eks_addon_version.pre[each.value].version
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"
}
