# Уязвимость 1: Публичный S3-бакет
resource "aws_s3_bucket" "internal_docs" {
  bucket = "heltor-corp-backups-2026"
}

resource "aws_s3_bucket_public_access_block" "open_access" {
  bucket = aws_s3_bucket.internal_docs.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# Уязвимость 2: Чувствительные данные в открытом виде
resource "aws_s3_object" "secrets" {
  bucket  = aws_s3_bucket.internal_docs.id
  key     = "prod-config.env"
  content = "AWS_SECRET_KEY=AKIA8472910482910482\nAWS_SECRET_ACCESS_KEY=wJalrXUtnFEMI/K7MDENG/bPxRfiCY9876543210\nDB_PASSWORD=ProdMasterPass99!"
AWS_SECRET_ACCESS_KEY=wJalrXUtnFEMI/K7MDENG/bPxRfiCYFAKEKEY123\nDB_PASSWORD=P@ssw0rd123!"
}

# Уязвимость 3: Нарушение принципа наименьших привилегий (AdministratorAccess)
resource "aws_iam_user" "dev_user" {
  name = "developer-alice"
}

resource "aws_iam_user_policy_attachment" "dev_admin" {
  user       = aws_iam_user.dev_user.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
