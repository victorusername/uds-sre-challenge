output "artifacts_bucket_name" {
  value = aws_s3_bucket.artifacts.bucket
}

output "log_group_name" {
  value = aws_cloudwatch_log_group.regdrive.name
}

output "gitlab_runner_role_arn" {
  value = aws_iam_role.gitlab_runner.arn
}
