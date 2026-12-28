output "node_group_name" {
  value = aws_eks_node_group.this.node_group_name
}

output "status" {
  value = aws_eks_node_group.this.status
}

output "autoscaling_group_names" {
  value = flatten([for r in aws_eks_node_group.this.resources : [for g in r.autoscaling_groups : g.name]])
}
