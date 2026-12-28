variable "cluster_name" {
  type = string
}

variable "name" {
  description = "Node group name."
  type        = string
}

variable "node_role_arn" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "ami_type" {
  description = "AL2023_x86_64_STANDARD, AL2023_ARM_64_STANDARD (Graviton), BOTTLEROCKET_x86_64, ..."
  type        = string
  default     = "AL2023_x86_64_STANDARD"
}

variable "capacity_type" {
  description = "ON_DEMAND or SPOT."
  type        = string
  default     = "ON_DEMAND"

  validation {
    condition     = contains(["ON_DEMAND", "SPOT"], var.capacity_type)
    error_message = "capacity_type must be ON_DEMAND or SPOT."
  }
}

variable "instance_types" {
  description = "For SPOT, list several similar types so EC2 has more pools to choose from."
  type        = list(string)
  default     = ["t3.medium"]
}

variable "disk_size" {
  type    = number
  default = 20
}

variable "desired_size" {
  type    = number
  default = 2
}

variable "min_size" {
  type    = number
  default = 2
}

variable "max_size" {
  type    = number
  default = 4
}

variable "labels" {
  type    = map(string)
  default = {}
}

variable "taints" {
  type = list(object({
    key    = string
    value  = string
    effect = string # NO_SCHEDULE | NO_EXECUTE | PREFER_NO_SCHEDULE
  }))
  default = []
}
