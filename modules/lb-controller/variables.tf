variable "cluster_name" {
  type = string
}

variable "region" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "controller_version" {
  description = "AWS Load Balancer Controller version (no leading v). Chart and IAM policy are pinned to it."
  type        = string
  default     = "3.6.3"
}

variable "namespace" {
  type    = string
  default = "kube-system"
}

variable "service_account" {
  type    = string
  default = "aws-load-balancer-controller"
}
