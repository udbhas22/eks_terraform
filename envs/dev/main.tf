# -----------------------------------------------------------------------------
# dev environment: wires the modules together in dependency order.
#
#   network ─┐
#   iam ─────┴─> eks (control plane + vpc-cni, kube-proxy, pod-identity-agent)
#                 └─> nodegroup (EC2 workers)
#                      └─> addons (coredns, metrics-server)
#                           └─> lb-controller (IAM + Pod Identity + Helm)
#                                └─> app (Deployment/Service/Ingress -> ALB)
# -----------------------------------------------------------------------------

locals {
  name = "${var.project}-${var.environment}" # e.g. eks-demo-dev
}

module "network" {
  source = "../../modules/network"

  name               = local.name
  cluster_name       = local.name
  region             = var.region
  vpc_cidr           = var.vpc_cidr
  az_count           = var.az_count
  single_nat_gateway = var.single_nat_gateway
}

module "iam" {
  source = "../../modules/iam"
  name   = local.name
}

module "eks" {
  source = "../../modules/eks"

  cluster_name              = local.name
  kubernetes_version        = var.kubernetes_version
  cluster_role_arn          = module.iam.cluster_role_arn
  subnet_ids                = module.network.private_subnet_ids
  public_access_cidrs       = var.api_allowed_cidrs
  enable_secrets_encryption = true
  cluster_admin_arns        = var.cluster_admin_arns

  # Depend on the WHOLE network module, not just the subnet IDs passed above.
  # Without this, `terraform destroy` deletes the NAT gateway, routes, public
  # subnets and IGW in parallel with the cluster - the nodes lose internet
  # access, the LB controller can't reach the ELB API to delete the ALB, and
  # the destroy hangs on the app's Ingress. With it, everything inside the
  # cluster is destroyed first and the network goes last.
  depends_on = [module.network]
}

module "nodegroup" {
  source = "../../modules/nodegroup"

  cluster_name   = module.eks.cluster_name # waits for vpc-cni etc.
  name           = "general"
  node_role_arn  = module.iam.node_role_arn
  subnet_ids     = module.network.private_subnet_ids
  capacity_type  = var.node_capacity_type
  instance_types = var.node_instance_types
  desired_size   = var.node_desired_size
  min_size       = var.node_min_size
  max_size       = var.node_max_size
  labels         = { workload = "general" }
}

module "addons" {
  source = "../../modules/addons"

  cluster_name       = module.eks.cluster_name
  kubernetes_version = module.eks.cluster_version

  depends_on = [module.nodegroup] # coredns/metrics-server need nodes to schedule on
}

module "lb_controller" {
  source = "../../modules/lb-controller"

  cluster_name       = module.eks.cluster_name
  region             = var.region
  vpc_id             = module.network.vpc_id
  controller_version = var.lb_controller_version

  depends_on = [module.addons]
}

module "app" {
  source = "../../modules/app"

  name            = "hello"
  namespace       = "web"
  host            = var.app_host
  certificate_arn = var.app_certificate_arn

  # The controller's admission webhook must be up before an Ingress can be
  # created - and on destroy, the app (and its ALB) goes first.
  depends_on = [module.lb_controller]
}
