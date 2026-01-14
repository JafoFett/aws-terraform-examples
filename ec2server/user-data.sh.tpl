#!/bin/bash
set -e

# Update system packages
dnf update -y

# Install basic utilities
dnf install -y \
    htop \
    vim \
    git \
    curl \
    wget \
    unzip

%{ if install_cloudwatch_agent ~}
# Install CloudWatch Agent
wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
rpm -U ./amazon-cloudwatch-agent.rpm
rm -f ./amazon-cloudwatch-agent.rpm

# Configure CloudWatch Agent for basic metrics
cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json <<'EOF'
{
  "metrics": {
    "namespace": "EC2/Custom",
    "metrics_collected": {
      "cpu": {
        "measurement": [
          {
            "name": "cpu_usage_idle",
            "rename": "CPU_IDLE",
            "unit": "Percent"
          },
          "cpu_usage_iowait"
        ],
        "metrics_collection_interval": 60,
        "totalcpu": false
      },
      "disk": {
        "measurement": [
          {
            "name": "used_percent",
            "rename": "DISK_USED",
            "unit": "Percent"
          }
        ],
        "metrics_collection_interval": 60,
        "resources": [
          "*"
        ]
      },
      "mem": {
        "measurement": [
          {
            "name": "mem_used_percent",
            "rename": "MEM_USED",
            "unit": "Percent"
          }
        ],
        "metrics_collection_interval": 60
      }
    }
  }
}
EOF

# Start CloudWatch Agent
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
    -a fetch-config \
    -m ec2 \
    -s \
    -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json

# Enable CloudWatch Agent to start on boot
systemctl enable amazon-cloudwatch-agent
%{ endif ~}

%{ if install_ssm_agent ~}
# Install SSM Agent (Amazon Linux 2023 has it pre-installed, but keeping for reference)
dnf install -y amazon-ssm-agent
systemctl enable amazon-ssm-agent
systemctl start amazon-ssm-agent
%{ endif ~}

# Create a welcome message
cat > /etc/motd <<'EOF'
******************************************************************************
 Welcome to ${instance_name}

 This instance was provisioned with Terraform.

 Instance Configuration:
 - OS: Amazon Linux 2023
 - CloudWatch Agent: ${install_cloudwatch_agent ? "Enabled" : "Disabled"}
 - SSM Agent: Enabled (pre-installed)

 Getting Started:
 - Connect via SSH or AWS Session Manager
 - Check CloudWatch for metrics and logs
 - View instance metadata: http://169.254.169.254/latest/meta-data/

******************************************************************************
EOF

# Log successful completion
echo "User data script completed successfully at $(date)" >> /var/log/user-data.log
