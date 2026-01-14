# AWS EC2 Instance - Terraform Example

This Terraform configuration creates a production-ready AWS EC2 instance following AWS best practices. The example is flexible and can be deployed in a custom VPC (including the VPC example from this repository), an existing VPC, or the default VPC.

## Features

- **Flexible Networking**: Deploy in the VPC example, existing VPC, or default VPC
- **Security Best Practices**: IMDSv2 required, encrypted EBS volumes, restrictive security groups
- **IAM Role**: Instance profile with SSM and CloudWatch permissions
- **Monitoring**: CloudWatch alarms for CPU utilization and status checks
- **CloudWatch Agent**: Optional installation for enhanced metrics
- **Session Manager**: SSM access without SSH keys
- **User Data**: Automated instance configuration on launch
- **Latest Amazon Linux 2023**: Automatically uses the latest AL2023 AMI
- **Cost Optimization**: Uses t3.micro by default (free tier eligible)

## Usage Patterns

### Pattern 1: Deploy in VPC Example (Recommended)

This pattern uses the VPC created by the VPC example in this repository:

```hcl
# terraform.tfvars
use_vpc_example           = true
vpc_example_state_path    = "../vpc/terraform.tfstate"
deploy_in_private_subnet  = false  # Use public subnet

instance_name = "my-web-server"
instance_type = "t3.micro"
key_name      = "my-keypair"
```

Then apply:
```bash
# First, create the VPC (if not already created)
cd ../vpc
terraform init && terraform apply

# Then create the EC2 instance
cd ../ec2server
terraform init
terraform apply
```

### Pattern 2: Deploy in Existing VPC

Use an existing VPC and subnet:

```hcl
# terraform.tfvars
vpc_id                = "vpc-0123456789abcdef0"
subnet_id             = "subnet-0123456789abcdef0"
associate_public_ip   = true

instance_name = "my-app-server"
instance_type = "t3.small"
```

### Pattern 3: Deploy in Default VPC

Deploy in the default VPC (simplest):

```bash
terraform init
terraform apply
```

The instance will automatically use the default VPC and first available subnet.

## Input Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| **Basic Configuration** ||||
| `aws_region` | string | `"us-east-1"` | AWS region to deploy resources |
| `instance_name` | string | `"example-ec2-instance"` | Name tag for the EC2 instance |
| `instance_type` | string | `"t3.micro"` | EC2 instance type |
| `ami_id` | string | `""` (auto-detect) | AMI ID (empty = latest Amazon Linux 2023) |
| `key_name` | string | `""` | SSH key pair name |
| **VPC Example Integration** ||||
| `use_vpc_example` | bool | `false` | Use outputs from VPC example |
| `vpc_example_state_path` | string | `"../vpc/terraform.tfstate"` | Path to VPC state file |
| `deploy_in_private_subnet` | bool | `false` | Deploy in private subnet (true) or public (false) |
| **Network Configuration** ||||
| `vpc_id` | string | `""` | VPC ID (empty = default VPC) |
| `subnet_id` | string | `""` | Subnet ID (empty = first available) |
| `associate_public_ip` | bool | `true` | Assign public IP address |
| **Security Configuration** ||||
| `allowed_ssh_cidr_blocks` | list(string) | `["0.0.0.0/0"]` | CIDR blocks for SSH access |
| `allowed_http_cidr_blocks` | list(string) | `["0.0.0.0/0"]` | CIDR blocks for HTTP/HTTPS access |
| `enable_detailed_monitoring` | bool | `false` | Enable detailed CloudWatch monitoring |
| `enable_termination_protection` | bool | `false` | Enable termination protection |
| **Storage Configuration** ||||
| `root_volume_size` | number | `20` | Root EBS volume size in GB |
| `root_volume_type` | string | `"gp3"` | Root volume type (gp3, gp2, io1, io2) |
| `root_volume_encrypted` | bool | `true` | Encrypt root EBS volume |
| `delete_on_termination` | bool | `true` | Delete root volume on termination |
| **IAM Configuration** ||||
| `create_iam_role` | bool | `true` | Create IAM role for instance |
| `iam_managed_policies` | list(string) | `["CloudWatchAgentServerPolicy"]` | Managed policy ARNs to attach |
| **User Data** ||||
| `user_data_script` | string | `""` | Custom user data script |
| `install_cloudwatch_agent` | bool | `true` | Install CloudWatch agent |
| `install_ssm_agent` | bool | `false` | Install SSM agent (pre-installed on AL2023) |
| **Tags** ||||
| `environment` | string | `"development"` | Environment name |
| `additional_tags` | map(string) | `{}` | Additional tags |

## Outputs

| Output | Description |
|--------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_arn` | EC2 instance ARN |
| `public_ip` | Public IP address |
| `public_dns` | Public DNS name |
| `private_ip` | Private IP address |
| `private_dns` | Private DNS name |
| `security_group_id` | Security group ID |
| `iam_role_arn` | IAM role ARN |
| `ssh_connection_string` | SSH connection command |
| `ssm_connection_command` | Session Manager connection command |

## AWS Best Practices

This configuration follows AWS best practices:

### Security
- ✅ **IMDSv2 Required**: Instance Metadata Service v2 is enforced
- ✅ **Encrypted EBS**: Root volume is encrypted by default
- ✅ **Security Groups**: Least privilege access with specific rules
- ✅ **IAM Role**: Instance profile with minimal required permissions
- ✅ **Session Manager**: SSM access without exposing SSH ports
- ✅ **CloudWatch Agent**: Enhanced monitoring and logging

### High Availability & Monitoring
- ✅ **CloudWatch Alarms**: CPU and status check monitoring
- ✅ **Detailed Monitoring**: Optional for production workloads
- ✅ **Health Checks**: Automated status monitoring

### Cost Optimization
- ✅ **Right-Sized Instance**: t3.micro default (free tier eligible)
- ✅ **GP3 Volumes**: Cost-effective storage by default
- ✅ **Resource Tagging**: Proper cost allocation
- ✅ **Delete on Termination**: Prevents orphaned EBS volumes

### Operational Excellence
- ✅ **Latest AMI**: Automatically uses latest Amazon Linux 2023
- ✅ **User Data**: Automated configuration on launch
- ✅ **Lifecycle Policies**: Prevents AMI drift
- ✅ **Descriptive Naming**: Clear resource identification

## Connecting to Your Instance

### Option 1: AWS Session Manager (Recommended)

No SSH key required, works in private subnets:

```bash
# Get the connection command from outputs
terraform output ssm_connection_command

# Or directly:
aws ssm start-session --target $(terraform output -raw instance_id)
```

### Option 2: SSH (Public Subnets)

If you specified a key pair and deployed in a public subnet:

```bash
# Get the SSH command from outputs
terraform output ssh_connection_string

# Or construct manually:
ssh -i ~/.ssh/your-key.pem ec2-user@$(terraform output -raw public_ip)
```

## Examples

### Example 1: Web Server in VPC Example

Deploy a web server in the public subnet of the VPC example:

```hcl
# terraform.tfvars
use_vpc_example          = true
deploy_in_private_subnet = false

instance_name = "web-server"
instance_type = "t3.small"
key_name      = "my-keypair"

allowed_ssh_cidr_blocks  = ["1.2.3.4/32"]  # Your IP
allowed_http_cidr_blocks = ["0.0.0.0/0"]

install_cloudwatch_agent = true
environment              = "production"
```

### Example 2: Database Server in Private Subnet

Deploy a database server in a private subnet (no public IP):

```hcl
# terraform.tfvars
use_vpc_example          = true
deploy_in_private_subnet = true

instance_name         = "db-server"
instance_type         = "t3.medium"
associate_public_ip   = false

root_volume_size      = 100
root_volume_type      = "gp3"

allowed_ssh_cidr_blocks = ["10.0.0.0/16"]  # VPC CIDR only

enable_detailed_monitoring     = true
enable_termination_protection  = true
environment                    = "production"
```

### Example 3: Development Instance (Minimal)

Simple development instance in default VPC:

```hcl
# terraform.tfvars
instance_name = "dev-instance"
instance_type = "t3.micro"
environment   = "development"

install_cloudwatch_agent = false
```

### Example 4: Custom User Data

Deploy with custom initialization script:

```hcl
# terraform.tfvars
instance_name = "app-server"

user_data_script = <<-EOF
#!/bin/bash
dnf update -y
dnf install -y docker
systemctl start docker
systemctl enable docker
usermod -a -G docker ec2-user
EOF
```

## Security Considerations

1. **SSH Access**: Restrict `allowed_ssh_cidr_blocks` to your IP only:
   ```hcl
   allowed_ssh_cidr_blocks = ["1.2.3.4/32"]
   ```

2. **Use Session Manager**: Prefer Session Manager over SSH (no open ports)

3. **Private Subnets**: Deploy sensitive workloads in private subnets:
   ```hcl
   deploy_in_private_subnet = true
   associate_public_ip      = false
   ```

4. **Security Groups**: Customize security group rules for your use case

5. **IAM Permissions**: Review and limit IAM managed policies

6. **Enable Termination Protection**: For production instances:
   ```hcl
   enable_termination_protection = true
   ```

## CloudWatch Monitoring

### Included Alarms

1. **CPU High**: Triggers when CPU > 80% for 10 minutes
2. **Status Check Failed**: Triggers on instance or system status check failure

### View Metrics

```bash
# View CPU utilization
aws cloudwatch get-metric-statistics \
  --namespace AWS/EC2 \
  --metric-name CPUUtilization \
  --dimensions Name=InstanceId,Value=$(terraform output -raw instance_id) \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 300 \
  --statistics Average
```

## Cost Estimation

Approximate monthly costs (us-east-1):

| Configuration | Instance | Storage | Total/Month |
|---------------|----------|---------|-------------|
| t3.micro + 20GB gp3 | $7.59 | $1.60 | **~$9** |
| t3.small + 20GB gp3 | $15.18 | $1.60 | **~$17** |
| t3.medium + 50GB gp3 | $30.37 | $4.00 | **~$34** |

*Prices are estimates and vary by region. NAT Gateway charges apply if using private subnet.*

## Troubleshooting

### Instance not accessible via SSH

- Check security group rules: `terraform output security_group_id`
- Verify instance has public IP: `terraform output public_ip`
- Confirm key pair is correct
- Use Session Manager as alternative

### Can't connect via Session Manager

- Verify IAM role is attached: `terraform output iam_role_arn`
- Check instance is in running state
- Ensure SSM agent is running (pre-installed on AL2023)
- Verify outbound internet access (private subnet needs NAT Gateway)

### CloudWatch agent not reporting

- SSH/SSM into instance: `systemctl status amazon-cloudwatch-agent`
- Check logs: `sudo tail -f /opt/aws/amazon-cloudwatch-agent/logs/amazon-cloudwatch-agent.log`
- Verify IAM permissions include `CloudWatchAgentServerPolicy`

### Using VPC example but getting errors

- Ensure VPC example is deployed first: `cd ../vpc && terraform apply`
- Check state file path is correct: `vpc_example_state_path`
- Verify VPC outputs exist: `terraform output -state=../vpc/terraform.tfstate`

## Clean Up

Destroy all resources:

```bash
terraform destroy
```

**Note**: If termination protection is enabled, you must disable it first:
```bash
aws ec2 modify-instance-attribute \
  --instance-id $(terraform output -raw instance_id) \
  --no-disable-api-termination

terraform destroy
```

## Next Steps

After deploying your EC2 instance:

1. **Install Applications**: Use user data or connect via SSH/SSM to install software
2. **Configure CloudWatch**: Set up custom metrics and logs
3. **Add Load Balancer**: Create ALB/NLB for production workloads
4. **Implement Auto Scaling**: Convert to launch template for ASG
5. **Backup Strategy**: Configure AWS Backup or EBS snapshots
6. **Update AMI**: Regularly update to latest Amazon Linux 2023 AMI

## Integration with VPC Example

This example seamlessly integrates with the VPC example:

```bash
# Step 1: Create VPC
cd aws-terraform-examples/vpc
terraform init && terraform apply

# Step 2: Deploy EC2 in VPC
cd ../ec2server
cat > terraform.tfvars <<EOF
use_vpc_example           = true
deploy_in_private_subnet  = false
instance_name             = "my-server"
EOF

terraform init && terraform apply

# Step 3: Get connection info
terraform output ssh_connection_string
terraform output ssm_connection_command
```

## Additional Resources

- [EC2 Documentation](https://docs.aws.amazon.com/ec2/)
- [Amazon Linux 2023](https://aws.amazon.com/linux/amazon-linux-2023/)
- [Session Manager](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager.html)
- [CloudWatch Agent](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/Install-CloudWatch-Agent.html)
- [IMDSv2](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/configuring-instance-metadata-service.html)
