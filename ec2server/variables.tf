# AWS Region
variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

# Instance Configuration
variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
  default     = "example-ec2-instance"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "AMI ID to use for the instance (leave empty to use latest Amazon Linux 2023)"
  type        = string
  default     = ""
}

variable "key_name" {
  description = "SSH key pair name for EC2 instance access"
  type        = string
  default     = ""
}

# Network Configuration
variable "vpc_id" {
  description = "VPC ID where the instance will be deployed (leave empty to use default VPC)"
  type        = string
  default     = ""
}

variable "subnet_id" {
  description = "Subnet ID where the instance will be deployed (leave empty to use first available subnet)"
  type        = string
  default     = ""
}

variable "associate_public_ip" {
  description = "Whether to associate a public IP address with the instance"
  type        = bool
  default     = true
}

# VPC Example Integration
variable "use_vpc_example" {
  description = "Set to true to use outputs from the VPC example (requires terraform_remote_state configuration)"
  type        = bool
  default     = false
}

variable "vpc_example_state_path" {
  description = "Path to the VPC example terraform.tfstate file (used when use_vpc_example = true)"
  type        = string
  default     = "../vpc/terraform.tfstate"
}

variable "deploy_in_private_subnet" {
  description = "When using VPC example, deploy in private subnet (false = public subnet)"
  type        = bool
  default     = false
}

# Security Configuration
variable "allowed_ssh_cidr_blocks" {
  description = "List of CIDR blocks allowed to SSH to the instance"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "allowed_http_cidr_blocks" {
  description = "List of CIDR blocks allowed to access HTTP on the instance"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "enable_detailed_monitoring" {
  description = "Enable detailed CloudWatch monitoring for the instance"
  type        = bool
  default     = false
}

variable "enable_termination_protection" {
  description = "Enable EC2 termination protection"
  type        = bool
  default     = false
}

# Storage Configuration
variable "root_volume_size" {
  description = "Size of the root EBS volume in GB"
  type        = number
  default     = 20
}

variable "root_volume_type" {
  description = "Type of the root EBS volume (gp3, gp2, io1, io2)"
  type        = string
  default     = "gp3"
}

variable "root_volume_encrypted" {
  description = "Whether to encrypt the root EBS volume"
  type        = bool
  default     = true
}

variable "delete_on_termination" {
  description = "Whether to delete the root volume on instance termination"
  type        = bool
  default     = true
}

# IAM Configuration
variable "create_iam_role" {
  description = "Whether to create an IAM role for the instance"
  type        = bool
  default     = true
}

variable "iam_managed_policies" {
  description = "List of IAM managed policy ARNs to attach to the instance role"
  type        = list(string)
  default     = ["arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"]
}

# User Data
variable "user_data_script" {
  description = "User data script to run on instance launch (leave empty for default)"
  type        = string
  default     = ""
}

variable "install_cloudwatch_agent" {
  description = "Whether to install CloudWatch agent in user data"
  type        = bool
  default     = true
}

variable "install_ssm_agent" {
  description = "Whether to install SSM agent in user data (Amazon Linux 2023 has it pre-installed)"
  type        = bool
  default     = false
}

# Environment and Tagging
variable "environment" {
  description = "Environment name (development, staging, production)"
  type        = string
  default     = "development"
}

variable "additional_tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}
