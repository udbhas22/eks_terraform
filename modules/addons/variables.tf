variable "cluster_name" {
  type = string
}

variable "kubernetes_version" {
  type = string
}

variable "addons" {
  description = "Managed add-ons to install after nodes exist."
  type        = list(string)
  default     = ["coredns", "metrics-server"]
}
