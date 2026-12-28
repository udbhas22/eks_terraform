variable "cluster_name" {
  type = string
}

variable "kubernetes_version" {
  description = "Kubernetes minor version, e.g. \"1.37\"."
  type        = string
}

variable "cluster_role_arn" {
  type = string
}

variable "subnet_ids" {
  description = "Subnets for the control-plane ENIs (use the private subnets)."
  type        = list(string)
}

variable "endpoint_public_access" {
  description = "Expose the Kubernetes API endpoint to the internet (needed to run kubectl/terraform from your laptop)."
  type        = bool
  default     = true
}

variable "public_access_cidrs" {
  description = "Who may reach the public API endpoint. Lock this to your IP / office / VPN CIDRs."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "support_type" {
  description = "STANDARD or EXTENDED upgrade policy."
  type        = string
  default     = "STANDARD"
}

variable "control_plane_log_types" {
  description = "Control-plane logs sent to CloudWatch: api, audit, authenticator, controllerManager, scheduler."
  type        = list(string)
  default     = ["api", "audit", "authenticator"]
}

variable "enable_secrets_encryption" {
  description = "Encrypt Kubernetes Secrets with a customer-managed KMS key."
  type        = bool
  default     = true
}

variable "cluster_admin_arns" {
  description = "Extra IAM principal ARNs (users/roles) to make cluster-admin, in addition to the creator."
  type        = list(string)
  default     = []
}
