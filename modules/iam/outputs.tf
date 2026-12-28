output "cluster_role_arn" {
  value = aws_iam_role.cluster.arn
  # Make sure the policy is attached before EKS tries to use the role
  depends_on = [aws_iam_role_policy_attachment.cluster]
}

output "node_role_arn" {
  value      = aws_iam_role.node.arn
  depends_on = [aws_iam_role_policy_attachment.node]
}

output "node_role_name" {
  value = aws_iam_role.node.name
}
