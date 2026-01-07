variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = "sa-east-1"
}

variable "environment" {
  type        = string
  description = "Environment name (dev/stg/prod)"
  default     = "stg"
}

variable "project" {
  type        = string
  description = "Project identifier"
  default     = "regdrive"
}

variable "gitlab_runner_role_name" {
  type        = string
  description = "IAM role name assumed by CI/CD"
  default     = "regdrive-gitlab-runner"
}
