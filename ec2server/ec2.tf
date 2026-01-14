# EC2 Instance with Best Practices
# This configuration creates a production-ready EC2 instance following AWS best practices

# Data source for VPC example state (if using VPC example)
data "terraform_remote_state" "vpc" {
  count   = var.use_vpc_example ? 1 : 0
  backend = "local"

  config = {
    path = var.vpc_example_state_path
  }
}

# Data source for latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

# Data source for default VPC (if not using custom VPC)
data "aws_vpc" "default" {
  count   = var.vpc_id == "" && !var.use_vpc_example ? 1 : 0
  default = true
}

# Data source for default subnet (if not using custom subnet)
data "aws_subnets" "default" {
  count = var.subnet_id == "" && !var.use_vpc_example ? 1 : 0

  filter {
    name   = "vpc-id"
    values = [var.vpc_id != "" ? var.vpc_id : data.aws_vpc.default[0].id]
  }

  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}

# Local variables for network configuration
locals {
  # Determine VPC ID
  vpc_id = var.use_vpc_example ? data.terraform_remote_state.vpc[0].outputs.vpc_id : (
    var.vpc_id != "" ? var.vpc_id : data.aws_vpc.default[0].id
  )

  # Determine subnet ID
  subnet_id = var.use_vpc_example ? (
    var.deploy_in_private_subnet ?
    data.terraform_remote_state.vpc[0].outputs.private_subnet_ids[0] :
    data.terraform_remote_state.vpc[0].outputs.public_subnet_ids[0]
    ) : (
    var.subnet_id != "" ? var.subnet_id : data.aws_subnets.default[0].ids[0]
  )

  # Determine AMI ID
  ami_id = var.ami_id != "" ? var.ami_id : data.aws_ami.amazon_linux_2023.id

  # Generate user data script
  user_data = var.user_data_script != "" ? var.user_data_script : templatefile("${path.module}/user-data.sh.tpl", {
    install_cloudwatch_agent = var.install_cloudwatch_agent
    install_ssm_agent        = var.install_ssm_agent
    instance_name            = var.instance_name
  })
}

# Security Group
resource "aws_security_group" "instance" {
  name_prefix = "${var.instance_name}-sg-"
  description = "Security group for ${var.instance_name}"
  vpc_id      = local.vpc_id

  # SSH access
  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ssh_cidr_blocks
  }

  # HTTP access
  ingress {
    description = "HTTP access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = var.allowed_http_cidr_blocks
  }

  # HTTPS access
  ingress {
    description = "HTTPS access"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = var.allowed_http_cidr_blocks
  }

  # Outbound internet access
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    {
      Name        = "${var.instance_name}-sg"
      Environment = var.environment
    },
    var.additional_tags
  )

  lifecycle {
    create_before_destroy = true
  }
}

# IAM Role for EC2 Instance
resource "aws_iam_role" "instance" {
  count = var.create_iam_role ? 1 : 0
  name  = "${var.instance_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = merge(
    {
      Name        = "${var.instance_name}-role"
      Environment = var.environment
    },
    var.additional_tags
  )
}

# Attach managed policies to IAM role
resource "aws_iam_role_policy_attachment" "managed_policies" {
  count      = var.create_iam_role ? length(var.iam_managed_policies) : 0
  role       = aws_iam_role.instance[0].name
  policy_arn = var.iam_managed_policies[count.index]
}

# Add SSM policy for Session Manager access
resource "aws_iam_role_policy_attachment" "ssm_policy" {
  count      = var.create_iam_role ? 1 : 0
  role       = aws_iam_role.instance[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# IAM Instance Profile
resource "aws_iam_instance_profile" "instance" {
  count = var.create_iam_role ? 1 : 0
  name  = "${var.instance_name}-profile"
  role  = aws_iam_role.instance[0].name

  tags = merge(
    {
      Name        = "${var.instance_name}-profile"
      Environment = var.environment
    },
    var.additional_tags
  )
}

# EC2 Instance
resource "aws_instance" "example" {
  ami           = local.ami_id
  instance_type = var.instance_type
  subnet_id     = local.subnet_id

  vpc_security_group_ids      = [aws_security_group.instance.id]
  associate_public_ip_address = var.associate_public_ip
  key_name                    = var.key_name != "" ? var.key_name : null
  iam_instance_profile        = var.create_iam_role ? aws_iam_instance_profile.instance[0].name : null

  user_data                   = local.user_data
  user_data_replace_on_change = false

  monitoring              = var.enable_detailed_monitoring
  disable_api_termination = var.enable_termination_protection

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = var.root_volume_type
    encrypted             = var.root_volume_encrypted
    delete_on_termination = var.delete_on_termination

    tags = merge(
      {
        Name        = "${var.instance_name}-root-volume"
        Environment = var.environment
      },
      var.additional_tags
    )
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # IMDSv2 required
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  tags = merge(
    {
      Name        = var.instance_name
      Environment = var.environment
    },
    var.additional_tags
  )

  lifecycle {
    ignore_changes = [ami, user_data]
  }
}

# CloudWatch Alarm for CPU utilization
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${var.instance_name}-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "This metric monitors EC2 CPU utilization"
  treat_missing_data  = "notBreaching"

  dimensions = {
    InstanceId = aws_instance.example.id
  }

  tags = merge(
    {
      Name        = "${var.instance_name}-cpu-alarm"
      Environment = var.environment
    },
    var.additional_tags
  )
}

# CloudWatch Alarm for status checks
resource "aws_cloudwatch_metric_alarm" "status_check" {
  alarm_name          = "${var.instance_name}-status-check"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "StatusCheckFailed"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Maximum"
  threshold           = 0
  alarm_description   = "This metric monitors EC2 instance status checks"
  treat_missing_data  = "notBreaching"

  dimensions = {
    InstanceId = aws_instance.example.id
  }

  tags = merge(
    {
      Name        = "${var.instance_name}-status-alarm"
      Environment = var.environment
    },
    var.additional_tags
  )
}
