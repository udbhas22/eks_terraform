# -----------------------------------------------------------------------------
# addons: EKS managed add-ons that run as normal Deployments, so they need
# nodes first (otherwise they sit Pending and Terraform times out waiting).
# Console equivalent: the add-on screens in Phase 3.
# -----------------------------------------------------------------------------

data "aws_eks_addon_version" "this" {
  for_each           = toset(var.addons)
  addon_name         = each.value
  kubernetes_version = var.kubernetes_version
  most_recent        = true
}

resource "aws_eks_addon" "this" {
  for_each = toset(var.addons)

  cluster_name                = var.cluster_name
  addon_name                  = each.value
  addon_version               = data.aws_eks_addon_version.this[each.value].version
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"
}
