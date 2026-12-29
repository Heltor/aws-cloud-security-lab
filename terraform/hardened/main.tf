# 1. Защищённый S3-бакет с шифрованием и версионированием
resource "aws_s3_bucket" "internal_docs" {
  bucket = "heltor-corp-backups-hardened-2026"
}

# Полная блокировка публичного доступа
resource "aws_s3_bucket_public_access_block" "strict_access" {
  bucket = aws_s3_bucket.internal_docs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Включаем шифрование по умолчанию (AES256)
resource "aws_s3_bucket_server_side_encryption_configuration" "bucket_encryption" {
  bucket = aws_s3_bucket.internal_docs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Включаем версионирование объектов для защиты от удаления/подмены
resource "aws_s3_bucket_versioning" "bucket_versioning" {
  bucket = aws_s3_bucket.internal_docs.id
  versioning_configuration {
    status = "Enabled"
  }
}

# 2. Вместо хранения паролей в S3 используем AWS Secrets Manager
resource "aws_secretsmanager_secret" "prod_db_secret" {
  name                    = "prod/database/credentials"
  recovery_window_in_days = 7
}

# 3. Принцип наименьших привилегий (Least Privilege) вместо AdministratorAccess
resource "aws_iam_user" "dev_user" {
  name = "developer-alice"
}

resource "aws_iam_policy" "dev_s3_read_only" {
  name        = "DeveloperS3ReadOnlyPolicy"
  description = "Allows read-only access only to the specific corporate bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.internal_docs.arn,
          "${aws_s3_bucket.internal_docs.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_user_policy_attachment" "dev_least_privilege" {
  user       = aws_iam_user.dev_user.name
  policy_arn = aws_iam_policy.dev_s3_read_only.arn
}
