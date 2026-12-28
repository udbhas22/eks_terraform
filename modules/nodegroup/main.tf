# -----------------------------------------------------------------------------
# nodegroup: EKS managed node group (an EC2 Auto Scaling group that joins the
# cluster by itself). Console equivalent: Phase 4.
# With authentication_mode = "API", EKS creates the node role's EC2_LINUX
# access entry automatically - the thing that broke in the console run.
# -----------------------------------------------------------------------------

resource "aws_eks_node_group" "this" {
  cluster_name    = var.cluster_name
  node_group_name = var.name
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.subnet_ids # private subnets only

  ami_type       = var.ami_type
  capacity_type  = var.capacity_type
  instance_types = var.instance_types
  disk_size      = var.disk_size

  scaling_config {
    desired_size = var.desired_size
    min_size     = var.min_size
    max_size     = var.max_size
  }

  update_config {
    max_unavailable = 1 # rolling updates, one node at a time
  }

  labels = var.labels

  dynamic "taint" {
    for_each = var.taints
    content {
      key    = taint.value.key
      value  = taint.value.value
      effect = taint.value.effect
    }
  }

  tags = { Name = "${var.cluster_name}-${var.name}" }

  lifecycle {
    # Let Cluster Autoscaler / Karpenter / humans change desired size
    # without Terraform fighting them on the next apply.
    ignore_changes = [scaling_config[0].desired_size]
  }
}
