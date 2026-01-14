variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, production)"
  type        = string
  default     = "production"
}

variable "bucket_prefix" {
  description = "Prefix for the S3 bucket name (must be globally unique)"
  type        = string
  default     = "example-bucket"
}

variable "logs_bucket_prefix" {
  description = "Prefix for the S3 access logs bucket name"
  type        = string
  default     = "example-logs"
}

variable "enable_versioning" {
  description = "Enable versioning for the S3 bucket"
  type        = bool
  default     = true
}

variable "enable_lifecycle" {
  description = "Enable lifecycle policies for cost optimization"
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "Number of days to retain access logs"
  type        = number
  default     = 90
}

variable "noncurrent_version_expiration_days" {
  description = "Number of days after which to expire noncurrent object versions"
  type        = number
  default     = 90
}

variable "transition_to_ia_days" {
  description = "Number of days before transitioning objects to Infrequent Access"
  type        = number
  default     = 30
}

variable "transition_to_glacier_days" {
  description = "Number of days before transitioning objects to Glacier Instant Retrieval"
  type        = number
  default     = 90
}

variable "transition_to_deep_archive_days" {
  description = "Number of days before transitioning objects to Deep Archive"
  type        = number
  default     = 180
}

variable "force_destroy" {
  description = "Allow destruction of bucket even if it contains objects (use with caution)"
  type        = bool
  default     = false
}

variable "additional_tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}
