# -----------------------------------------------------------------------------
# lb-controller: AWS Load Balancer Controller.
# Watches Ingress / Service objects and creates ALBs / NLBs for them.
#   IAM policy  -> IAM role trusted by EKS Pod Identity
#   Pod Identity association -> binds that role to the controller's ServiceAccount
#   Helm release -> installs the controller into kube-system
# -----------------------------------------------------------------------------

# Upstream-maintained IAM policy, pinned to the SAME version as the chart.
data "http" "iam_policy" {
  url = "https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/v${var.controller_version}/docs/install/iam_policy.json"

  lifecycle {
    postcondition {
      condition     = self.status_code == 200
      error_message = "Could not download the LB controller IAM policy for v${var.controller_version}."
    }
  }
}

resource "aws_iam_policy" "this" {
  name        = "${var.cluster_name}-aws-lb-controller"
  description = "AWS Load Balancer Controller v${var.controller_version}"
  policy      = data.http.iam_policy.response_body
}

# EKS Pod Identity: the role is assumed by the pods.eks.amazonaws.com service.
# Simpler than IRSA: no OIDC provider, no annotations on the ServiceAccount.
data "aws_iam_policy_document" "assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole", "sts:TagSession"]
    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = "${var.cluster_name}-aws-lb-controller"
  assume_role_policy = data.aws_iam_policy_document.assume.json
}

resource "aws_iam_role_policy_attachment" "this" {
  role       = aws_iam_role.this.name
  policy_arn = aws_iam_policy.this.arn
}

resource "aws_eks_pod_identity_association" "this" {
  cluster_name    = var.cluster_name
  namespace       = var.namespace
  service_account = var.service_account
  role_arn        = aws_iam_role.this.arn
}

resource "helm_release" "this" {
  name       = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  version    = var.controller_version # since v3.0 the chart version == controller version
  namespace  = var.namespace

  wait    = true
  timeout = 600

  values = [yamlencode({
    clusterName  = var.cluster_name
    region       = var.region
    vpcId        = var.vpc_id # set explicitly so the controller doesn't need IMDS
    replicaCount = 2
    serviceAccount = {
      create = true
      name   = var.service_account
    }
  })]

  # Credentials must exist before the controller pods start
  depends_on = [
    aws_iam_role_policy_attachment.this,
    aws_eks_pod_identity_association.this,
  ]
}
