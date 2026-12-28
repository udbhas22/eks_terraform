variable "project" {
  type    = string
  default = "eks-demo"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "region" {
  type    = string
  default = "us-east-1"
}

# ---------------- network ----------------
variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "az_count" {
  type    = number
  default = 2
}

variable "single_nat_gateway" {
  description = "true for dev (cheaper), false for prod (one NAT per AZ)."
  type        = bool
  default     = true
}

# ---------------- cluster ----------------
variable "kubernetes_version" {
  type    = string
  default = "1.37"
}

variable "api_allowed_cidrs" {
  description = "CIDRs allowed to reach the public Kubernetes API endpoint. Set to your IP, e.g. [\"203.0.113.10/32\"]."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "cluster_admin_arns" {
  description = "Extra IAM users/roles to grant cluster-admin (the identity running terraform gets it automatically)."
  type        = list(string)
  default     = []
}

# ---------------- nodes ----------------
variable "node_capacity_type" {
  type    = string
  default = "ON_DEMAND"
}

variable "node_instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "node_min_size" {
  type    = number
  default = 2
}

variable "node_max_size" {
  type    = number
  default = 4
}

# ---------------- load balancer + app ----------------
variable "lb_controller_version" {
  type    = string
  default = "3.6.3"
}

variable "app_host" {
  description = "Optional hostname for the app Ingress (leave empty to use the ALB DNS name)."
  type        = string
  default     = ""
}

variable "app_certificate_arn" {
  description = "Optional ACM certificate ARN to enable HTTPS on the ALB."
  type        = string
  default     = ""
}
