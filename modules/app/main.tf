# -----------------------------------------------------------------------------
# app: a sample web app shipped as a small local Helm chart (./chart):
# Deployment + Service + Ingress + HPA + PodDisruptionBudget.
# The Ingress (class "alb") makes the LB controller create a public ALB.
# Console equivalent: Phase 6, but with an ALB instead of a Classic LB.
# -----------------------------------------------------------------------------

locals {
  https = var.certificate_arn != ""

  ingress_annotations = merge(
    {
      "alb.ingress.kubernetes.io/scheme"           = "internet-facing"
      "alb.ingress.kubernetes.io/target-type"      = "ip" # ALB -> pod IPs directly (VPC CNI)
      "alb.ingress.kubernetes.io/healthcheck-path" = var.health_check_path
      "alb.ingress.kubernetes.io/listen-ports"     = local.https ? jsonencode([{ HTTP = 80 }, { HTTPS = 443 }]) : jsonencode([{ HTTP = 80 }])
      "alb.ingress.kubernetes.io/inbound-cidrs"    = join(",", var.allowed_cidrs)
      "alb.ingress.kubernetes.io/tags"             = "app=${var.name}"
    },
    local.https ? {
      "alb.ingress.kubernetes.io/certificate-arn" = var.certificate_arn
      "alb.ingress.kubernetes.io/ssl-redirect"    = "443"
      "alb.ingress.kubernetes.io/ssl-policy"      = "ELBSecurityPolicy-TLS13-1-2-2021-06"
    } : {}
  )
}

resource "helm_release" "this" {
  name             = var.name
  chart            = "${path.module}/chart"
  namespace        = var.namespace
  create_namespace = true

  wait    = true
  timeout = 600

  values = [yamlencode({
    image = {
      repository = var.image_repository
      tag        = var.image_tag
    }
    containerPort   = var.container_port
    healthCheckPath = var.health_check_path
    replicas        = var.replicas
    autoscaling = {
      enabled     = true
      minReplicas = var.replicas
      maxReplicas = var.max_replicas
      targetCPU   = 70
    }
    ingress = {
      host        = var.host
      annotations = local.ingress_annotations
    }
  })]
}
