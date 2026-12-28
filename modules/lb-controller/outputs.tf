output "role_arn" {
  value = aws_iam_role.this.arn
}

output "release_version" {
  value = helm_release.this.version
}
