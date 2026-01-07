locals {
  name_prefix = "${var.project}-${var.environment}"
}

# TODO 1: Criar um bucket S3 para armazenar artefatos de pipeline
resource "aws_s3_bucket" "artifacts" {
  bucket        = "${local.name_prefix}-artifacts"
  force_destroy = false
}

# TODO 2: Configurar versioning
resource "aws_s3_bucket_versioning" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id
  versioning_configuration {
    status = "Enabled"
  }
}

# TODO 3: Configurar encryption (SSE-S3)
resource "aws_s3_bucket_server_side_encryption_configuration" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# TODO 4: Block public access
resource "aws_s3_bucket_public_access_block" "artifacts" {
  bucket                  = aws_s3_bucket.artifacts.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# TODO 5: Lifecycle policy (Expira temp/ em 30 dias, releases/ fica protegido)
resource "aws_s3_bucket_lifecycle_configuration" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  rule {
    id     = "expire-temporary-artifacts"
    status = "Enabled"

    filter {
      prefix = "temp/"
    }

    expiration {
      days = 30
    }
  }
}

# CloudWatch Log Group para logs de aplicacao/infra
resource "aws_cloudwatch_log_group" "regdrive" {
  name              = "/${local.name_prefix}/platform"
  retention_in_days = 14
}

# TODO 6: IAM role para CI/CD (GitLab Runner)
resource "aws_iam_role" "gitlab_runner" {
  name               = var.gitlab_runner_role_name
  assume_role_policy = data.aws_iam_policy_document.gitlab_assume_role.json
}

data "aws_iam_policy_document" "gitlab_assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::123456789012:root"]
    }
    actions = ["sts:AssumeRole"]
  }
}

# TODO 7: Criar e anexar policy (Least Privilege)
resource "aws_iam_policy" "gitlab_runner_policy" {
  name        = "${local.name_prefix}-gitlab-runner-policy"
  description = "Permissoes granulares para o GitLab Runner operar artefatos e logs"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket",
          "s3:GetBucketVersioning"
        ]
        Resource = [
          aws_s3_bucket.artifacts.arn,
          "${aws_s3_bucket.artifacts.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "${aws_cloudwatch_log_group.regdrive.arn}:*"
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:PutImage"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "gitlab_runner_attach" {
  role       = aws_iam_role.gitlab_runner.name
  policy_arn = aws_iam_policy.gitlab_runner_policy.arn
}