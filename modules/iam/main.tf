# -----------------------------------------------------------------------------
# iam: the two roles EKS needs. Console equivalent: Phase 2.
# -----------------------------------------------------------------------------

# ---------------- Cluster role: assumed by the EKS control plane --------------
data "aws_iam_policy_document" "cluster_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole", "sts:TagSession"]
    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "cluster" {
  name               = "${var.name}-cluster-role"
  assume_role_policy = data.aws_iam_policy_document.cluster_assume.json
}

resource "aws_iam_role_policy_attachment" "cluster" {
  role       = aws_iam_role.cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

# ---------------- Node role: assumed by every EC2 worker node -----------------
data "aws_iam_policy_document" "node_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "node" {
  name               = "${var.name}-node-role"
  assume_role_policy = data.aws_iam_policy_document.node_assume.json
}

locals {
  node_policies = {
    worker = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"          # join cluster, describe EC2
    cni    = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"               # VPC CNI assigns pod IPs
    ecr    = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly" # pull images from ECR
    ssm    = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"       # shell via Session Manager, no SSH
  }
}

resource "aws_iam_role_policy_attachment" "node" {
  for_each   = local.node_policies
  role       = aws_iam_role.node.name
  policy_arn = each.value
}
