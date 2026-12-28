variable "name" {
  description = "Prefix for every resource name."
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name, used in the kubernetes.io/cluster/<name> subnet tag."
  type        = string
}

variable "region" {
  description = "AWS Region (used for the S3 endpoint service name)."
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR. A /16 leaves room: the VPC CNI gives every pod a VPC IP."
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Number of Availability Zones (EKS needs at least 2)."
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "az_count must be 2 or 3."
  }
}

variable "single_nat_gateway" {
  description = "true = one NAT for the whole VPC (cheaper). false = one NAT per AZ (survives an AZ outage)."
  type        = bool
  default     = true
}
