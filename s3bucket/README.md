# S3 Bucket with AWS Best Practices

This Terraform configuration creates a secure, production-ready S3 bucket following AWS best practices.

## Features

### Security
- ✅ All public access blocked
- ✅ Versioning enabled (configurable)
- ✅ Server-side encryption with AES256
- ✅ HTTPS-only access enforced via bucket policy
- ✅ Access logging enabled

### Cost Optimization
- ✅ Lifecycle policies for automatic transitions:
  - Standard → Infrequent Access (configurable, default 30 days)
  - Infrequent Access → Glacier Instant Retrieval (configurable, default 90 days)
  - Glacier → Deep Archive (configurable, default 180 days)
- ✅ Automatic cleanup of old versions (configurable, default 90 days)
- ✅ Abort incomplete multipart uploads after 7 days
- ✅ Log retention policy (configurable, default 90 days)

## Usage

### Basic Usage

```bash
# Initialize Terraform
terraform init

# Preview changes
terraform plan

# Apply configuration
terraform apply

# Destroy resources
terraform destroy
```

### Custom Configuration

Create a `terraform.tfvars` file:

```hcl
aws_region      = "us-west-2"
environment     = "staging"
bucket_prefix   = "my-app-data"
log_retention_days = 30

additional_tags = {
  Team    = "Platform"
  CostCenter = "Engineering"
}
```

### Using as a Module

```hcl
module "s3_bucket" {
  source = "./s3bucket"

  aws_region              = "us-east-1"
  environment             = "production"
  bucket_prefix           = "myapp-data"
  enable_versioning       = true
  enable_lifecycle        = true
  log_retention_days      = 90
  
  additional_tags = {
    Application = "MyApp"
    Team        = "Platform"
  }
}

# Access outputs
output "bucket_name" {
  value = module.s3_bucket.bucket_id
}
```

## Variables

| Variable | Description | Type | Default |
|----------|-------------|------|---------|
| `aws_region` | AWS region | string | `us-east-1` |
| `environment` | Environment name | string | `production` |
| `bucket_prefix` | S3 bucket name prefix | string | `example-bucket` |
| `enable_versioning` | Enable versioning | bool | `true` |
| `enable_lifecycle` | Enable lifecycle policies | bool | `true` |
| `log_retention_days` | Log retention period | number | `90` |
| `transition_to_ia_days` | Days before IA transition | number | `30` |
| `transition_to_glacier_days` | Days before Glacier transition | number | `90` |
| `transition_to_deep_archive_days` | Days before Deep Archive | number | `180` |
| `force_destroy` | Allow bucket deletion with objects | bool | `false` |

## Outputs

| Output | Description |
|--------|-------------|
| `bucket_id` | The name of the S3 bucket |
| `bucket_arn` | The ARN of the S3 bucket |
| `bucket_domain_name` | The bucket domain name |
| `logs_bucket_id` | The name of the access logs bucket |
| `versioning_enabled` | Whether versioning is enabled |

## Resources Created

1. **Main S3 Bucket** - Primary storage bucket with all security features
2. **Logs Bucket** - Separate bucket for access logs
3. **Bucket Policies** - Enforce HTTPS-only access
4. **Lifecycle Rules** - Automated cost optimization
5. **Encryption Configuration** - Server-side encryption
6. **Public Access Block** - Prevent public access
7. **Versioning** - Protect against accidental deletions

## AWS Best Practices Compliance

This configuration follows AWS Well-Architected Framework principles:

- **Security**: Encryption at rest, block public access, HTTPS-only
- **Cost Optimization**: Lifecycle policies, log retention
- **Operational Excellence**: Access logging, tagging strategy
- **Reliability**: Versioning, lifecycle management
- **Performance Efficiency**: Regional deployment, appropriate storage classes

## Requirements

- Terraform >= 1.5.0
- AWS Provider ~> 5.0
- Valid AWS credentials configured

## Notes

- Bucket names must be globally unique (uses `bucket_prefix` to auto-generate)
- Access logs are stored in a separate bucket for security isolation
- Set `force_destroy = true` only in non-production environments for easy cleanup
- Adjust lifecycle transition days based on your data access patterns
