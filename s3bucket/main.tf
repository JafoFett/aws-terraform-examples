# S3 Bucket with AWS Best Practices
# This configuration creates a secure S3 bucket following AWS security best practices

# Main S3 Bucket
resource "aws_s3_bucket" "example" {
  bucket_prefix = "${var.bucket_prefix}-"
  force_destroy = var.force_destroy

  tags = merge(
    {
      Name        = "Example S3 Bucket"
      Environment = var.environment
      ManagedBy   = "Terraform"
    },
    var.additional_tags
  )
}

# Enable Versioning
resource "aws_s3_bucket_versioning" "example" {
  count  = var.enable_versioning ? 1 : 0
  bucket = aws_s3_bucket.example.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Server-Side Encryption (SSE-S3)
resource "aws_s3_bucket_server_side_encryption_configuration" "example" {
  bucket = aws_s3_bucket.example.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

# Block All Public Access
resource "aws_s3_bucket_public_access_block" "example" {
  bucket = aws_s3_bucket.example.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Lifecycle Rules for Cost Optimization
resource "aws_s3_bucket_lifecycle_configuration" "example" {
  count  = var.enable_lifecycle ? 1 : 0
  bucket = aws_s3_bucket.example.id

  rule {
    id     = "transition-to-ia"
    status = "Enabled"

    transition {
      days          = var.transition_to_ia_days
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = var.transition_to_glacier_days
      storage_class = "GLACIER_IR"
    }

    transition {
      days          = var.transition_to_deep_archive_days
      storage_class = "DEEP_ARCHIVE"
    }
  }

  rule {
    id     = "delete-old-versions"
    status = "Enabled"

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_version_expiration_days
    }
  }

  rule {
    id     = "abort-incomplete-multipart"
    status = "Enabled"

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

# S3 Bucket for Access Logs
resource "aws_s3_bucket" "example_logs" {
  bucket_prefix = "${var.logs_bucket_prefix}-"
  force_destroy = var.force_destroy

  tags = merge(
    {
      Name        = "Example S3 Access Logs"
      Environment = var.environment
      ManagedBy   = "Terraform"
    },
    var.additional_tags
  )
}

# Block Public Access for Logs Bucket
resource "aws_s3_bucket_public_access_block" "example_logs" {
  bucket = aws_s3_bucket.example_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Enable Server-Side Encryption for Logs Bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "example_logs" {
  bucket = aws_s3_bucket.example_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

# Lifecycle Rule for Logs (Delete after specified days)
resource "aws_s3_bucket_lifecycle_configuration" "example_logs" {
  bucket = aws_s3_bucket.example_logs.id

  rule {
    id     = "delete-old-logs"
    status = "Enabled"

    expiration {
      days = var.log_retention_days
    }
  }
}

# Enable Access Logging
resource "aws_s3_bucket_logging" "example" {
  bucket = aws_s3_bucket.example.id

  target_bucket = aws_s3_bucket.example_logs.id
  target_prefix = "access-logs/"
}

# Bucket Policy - Enforce HTTPS Only
resource "aws_s3_bucket_policy" "example" {
  bucket = aws_s3_bucket.example.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "EnforceHTTPSOnly"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.example.arn,
          "${aws_s3_bucket.example.arn}/*"
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })
}
