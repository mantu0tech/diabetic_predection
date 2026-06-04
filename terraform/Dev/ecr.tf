resource "aws_ecr_repository" "ml" {
  name                 = "ml"
  image_tag_mutability = "IMMUTABLE"   # tags can never be overwritten — safety
  tags = { Project = "diabetes-mlops", Env = "dev" }
}

resource "aws_ecr_repository_policy" "crossaccount" {
  repository = aws_ecr_repository.ml.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowProdAccountPull"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.prod_account_id}:root"  # replace with your real prod account ID
        }
        Action = [
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:BatchCheckLayerAvailability",
          "ecr:DescribeImages",
          "ecr:DescribeRepositories",
          "ecr:GetRepositoryPolicy",
          "ecr:ListImages"
        ]
      }
    ]
  })
}

resource "aws_ecr_repository_policy" "mlcross_account" {
  repository = aws_ecr_repository.ml.name
  policy     = aws_ecr_repository_policy.crossaccount.policy
}

output "ml_ecr_uri" { value = aws_ecr_repository.ml.repository_url }