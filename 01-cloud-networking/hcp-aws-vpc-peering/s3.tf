# VPC Endpoint for S3 (Gateway type)
resource "aws_vpc_endpoint" "s3-main" {
  vpc_id            = aws_vpc.peering-vpc.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private-rtb.id]

  tags = {
    Name = "s3-vpce"
  }
}

# S3 Bucket
resource "aws_s3_bucket" "main" {
  bucket = "s3-bucket-${var.region}-${formatdate("YYYYMMDD", timestamp())}"

  tags = {
    Name        = "S3 Storage Bucket"
    Environment = "Development"
  }

  lifecycle {
    ignore_changes = [bucket]
  }
}

# Enable versioning
resource "aws_s3_bucket_versioning" "main" {
  bucket = aws_s3_bucket.main.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Block public access
resource "aws_s3_bucket_public_access_block" "main" {
  bucket = aws_s3_bucket.main.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_object" "upload_file" {
  bucket = aws_s3_bucket.main.id
  key    = "vault_1.20.4_linux_386.zip"
  source = "${path.module}/vault_1.20.4_linux_386.zip"
}
