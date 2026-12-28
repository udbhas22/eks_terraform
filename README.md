# EKS on AWS with Terraform (modules + ALB)

The same cluster you built by hand in the console, as code — plus the
AWS Load Balancer Controller and a sample app published through a public ALB.

```
eks-terraform/
├── bootstrap/            # once per account: S3 bucket for Terraform state
├── envs/dev/             # root module for the dev environment (run terraform here)
│   ├── backend.tf        # S3 backend, native locking
│   ├── providers.tf      # aws + helm (helm authenticates to the new cluster)
│   ├── main.tf           # wires the modules together
│   ├── variables.tf / terraform.tfvars / outputs.tf
└── modules/
    ├── network/          # VPC, 2 AZs, public+private subnets, IGW, NAT, S3 endpoint, LB subnet tags
    ├── iam/              # cluster role + node role
    ├── eks/              # control plane, access entries, KMS, vpc-cni/kube-proxy/pod-identity add-ons
    ├── nodegroup/        # managed node group (AL2023, private subnets)
    ├── addons/           # coredns + metrics-server (after nodes exist)
    ├── lb-controller/    # IAM policy + Pod Identity + Helm chart
    └── app/              # local Helm chart: Deployment, Service, Ingress (ALB), HPA, PDB
```

## Prerequisites

- Terraform >= 1.11, AWS CLI v2, kubectl, credentials for an IAM user/role with admin-level rights
- `aws sts get-caller-identity` shows the identity you expect — it becomes cluster-admin

## Deploy

```bash
# 1. State bucket (once)
cd bootstrap
terraform init && terraform apply
# note the state_bucket output

# 2. Cluster + everything else
cd ../envs/dev
cp backend.hcl.example backend.hcl      # put the bucket name in it
terraform init -backend-config=backend.hcl
terraform validate
terraform plan -out tfplan
terraform apply tfplan                  # ~20-25 min

# 3. Use it
$(terraform output -raw configure_kubectl)
kubectl get nodes
kubectl -n web get ingress hello        # ADDRESS = ALB DNS name (allow 2-3 min for DNS)
```

## Destroy (order matters)

The ALB is created by the controller, not by Terraform. Remove the app first so
the controller can delete its ALB, then remove the rest:

```bash
terraform destroy -target=module.app
sleep 90                                 # let the controller delete the ALB + its security groups
terraform destroy
```

If VPC deletion hangs, check EC2 → Load Balancers and Security Groups for
leftovers tagged `elbv2.k8s.aws/cluster`.

## Cost (approx., us-east-1, on-demand)

Control plane $0.10/h · 2× t3.medium ~$0.083/h · 1 NAT ~$0.045/h + data ·
ALB ~$0.0225/h + LCUs · KMS key $1/month · CloudWatch logs per GB.
Roughly **$0.25–0.30/hour**. Destroy when you're done.

## Production checklist

- `single_nat_gateway = false` (one NAT per AZ), `az_count = 3`
- Restrict `api_allowed_cidrs`; or make the endpoint private and run Terraform from inside the VPC/CI
- `app_certificate_arn` for HTTPS; add AWS WAF to the ALB
- Separate `envs/prod` folder + separate state key (copy `envs/dev`)
- Karpenter or Cluster Autoscaler for node scaling
- Move the CNI policy from the node role to a Pod Identity role for `aws-node`
