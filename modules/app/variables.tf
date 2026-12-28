variable "name" {
  type    = string
  default = "hello"
}

variable "namespace" {
  type    = string
  default = "web"
}

variable "image_repository" {
  type    = string
  default = "public.ecr.aws/nginx/nginx"
}

variable "image_tag" {
  description = "Pin a real version in production; 'stable' keeps the demo working."
  type        = string
  default     = "stable"
}

variable "container_port" {
  type    = number
  default = 80
}

variable "health_check_path" {
  type    = string
  default = "/"
}

variable "replicas" {
  type    = number
  default = 2
}

variable "max_replicas" {
  type    = number
  default = 6
}

variable "host" {
  description = "Optional hostname for the Ingress rule (e.g. app.example.com). Empty = match any host."
  type        = string
  default     = ""
}

variable "certificate_arn" {
  description = "Optional ACM certificate ARN. When set, the ALB listens on 443 and redirects 80 -> 443."
  type        = string
  default     = ""
}

variable "allowed_cidrs" {
  description = "Who can reach the ALB."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
