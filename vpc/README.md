# AWS VPC with Public and Private Subnets - Terraform Example

This Terraform configuration creates a production-ready AWS VPC with public and private subnets, NAT Gateway, Internet Gateway, and VPC Flow Logs. This example follows AWS best practices for network architecture and security.

## Features

- **VPC**: Configurable CIDR block with DNS hostnames and support enabled
- **Public Subnets**: 2 public subnets across multiple availability zones with auto-assign public IP
- **Private Subnets**: 2 private subnets for backend resources
- **Internet Gateway**: Provides internet access to public subnets
- **NAT Gateway**: Provides outbound internet access for private subnets
- **Route Tables**: Separate route tables for public and private subnets
- **VPC Flow Logs**: CloudWatch logging for network traffic analysis
- **High Availability**: Resources deployed across multiple availability zones
- **Cost Optimization**: Option for single NAT Gateway to reduce costs in dev/test environments

## Architecture

```
Internet
   |
Internet Gateway
   |
Public Subnets (2 AZs)
   |
NAT Gateway(s)
   |
Private Subnets (2 AZs)
```

## Usage

### Basic Usage

```hcl
terraform init
terraform plan
terraform apply
```

### Custom Configuration

Create a `terraform.tfvars` file:

```hcl
vpc_name       = "my-production-vpc"
vpc_cidr       = "10.0.0.0/16"
environment    = "production"

public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]

enable_nat_gateway   = true
single_nat_gateway   = false  # Set to true for cost savings (less HA)

enable_flow_logs           = true
flow_logs_retention_days   = 7

additional_tags = {
  Team    = "Platform"
  Project = "Core-Infrastructure"
}
```

### Cost-Optimized Configuration (Dev/Test)

For development or testing environments, reduce costs with a single NAT Gateway:

```hcl
vpc_name           = "dev-vpc"
environment        = "development"
single_nat_gateway = true  # Only one NAT Gateway for all AZs
```

## Input Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `aws_region` | string | `"us-east-1"` | AWS region to deploy resources |
| `vpc_name` | string | `"example-vpc"` | Name of the VPC |
| `vpc_cidr` | string | `"10.0.0.0/16"` | CIDR block for the VPC |
| `public_subnet_cidrs` | list(string) | `["10.0.1.0/24", "10.0.2.0/24"]` | CIDR blocks for public subnets |
| `private_subnet_cidrs` | list(string) | `["10.0.11.0/24", "10.0.12.0/24"]` | CIDR blocks for private subnets |
| `availability_zones` | list(string) | `[]` (auto-detect) | Availability zones to use |
| `environment` | string | `"development"` | Environment name (development, staging, production) |
| `enable_dns_hostnames` | bool | `true` | Enable DNS hostnames in the VPC |
| `enable_dns_support` | bool | `true` | Enable DNS support in the VPC |
| `enable_nat_gateway` | bool | `true` | Enable NAT Gateways for private subnets |
| `single_nat_gateway` | bool | `false` | Use a single NAT Gateway for all AZs (cost savings) |
| `enable_vpn_gateway` | bool | `false` | Enable VPN Gateway for the VPC |
| `enable_flow_logs` | bool | `true` | Enable VPC Flow Logs to CloudWatch |
| `flow_logs_retention_days` | number | `7` | Retention period for Flow Logs |
| `additional_tags` | map(string) | `{}` | Additional tags to apply to all resources |

## Outputs

| Output | Description |
|--------|-------------|
| `vpc_id` | The ID of the VPC |
| `vpc_cidr` | The CIDR block of the VPC |
| `vpc_arn` | The ARN of the VPC |
| `internet_gateway_id` | The ID of the Internet Gateway |
| `public_subnet_ids` | List of public subnet IDs |
| `public_subnet_cidrs` | List of public subnet CIDR blocks |
| `public_route_table_id` | ID of the public route table |
| `private_subnet_ids` | List of private subnet IDs |
| `private_subnet_cidrs` | List of private subnet CIDR blocks |
| `private_route_table_ids` | List of private route table IDs |
| `nat_gateway_ids` | List of NAT Gateway IDs |
| `nat_gateway_public_ips` | List of NAT Gateway public IPs |
| `vpn_gateway_id` | The ID of the VPN Gateway (if enabled) |
| `flow_logs_log_group_name` | CloudWatch log group for VPC Flow Logs |
| `availability_zones` | List of availability zones used |

## AWS Best Practices

This configuration follows AWS best practices:

### Network Architecture
- ✅ **Multi-AZ Deployment**: Subnets span multiple availability zones for high availability
- ✅ **Public/Private Separation**: Clear separation between public-facing and private resources
- ✅ **NAT Gateway**: Private subnets can access the internet without exposing resources
- ✅ **Route Table Isolation**: Separate route tables for public and private subnets

### Security
- ✅ **VPC Flow Logs**: Network traffic logging for security analysis and troubleshooting
- ✅ **Private Subnets**: Backend resources isolated from direct internet access
- ✅ **Least Privilege**: IAM role for Flow Logs follows principle of least privilege

### High Availability
- ✅ **Multi-AZ NAT Gateways**: By default, NAT Gateway per AZ for redundancy
- ✅ **Availability Zone Distribution**: Resources distributed across multiple AZs
- ✅ **Fault Tolerance**: Failure in one AZ doesn't affect resources in other AZs

### Cost Optimization
- ✅ **Configurable NAT**: Option for single NAT Gateway in non-production environments
- ✅ **Flow Logs Retention**: Configurable retention period to manage costs
- ✅ **Right-sized Subnets**: Efficient CIDR allocation without waste

### Operational Excellence
- ✅ **Descriptive Naming**: Clear, consistent naming conventions
- ✅ **Comprehensive Tags**: Resources tagged for cost allocation and management
- ✅ **Automated Monitoring**: Flow Logs enable automated network monitoring

## NAT Gateway Costs

NAT Gateways incur hourly charges and data processing fees. Consider these options:

### High Availability (Production)
- Multiple NAT Gateways (one per AZ)
- Higher cost but eliminates single point of failure
- Recommended for production workloads

```hcl
enable_nat_gateway = true
single_nat_gateway = false
```

### Cost-Optimized (Dev/Test)
- Single NAT Gateway for all private subnets
- Lower cost but single point of failure
- Recommended for development/testing

```hcl
enable_nat_gateway = true
single_nat_gateway = true
```

### No NAT Gateway (Isolated)
- No outbound internet access from private subnets
- Lowest cost but limits functionality
- Use VPC endpoints for AWS services

```hcl
enable_nat_gateway = false
```

## VPC Flow Logs

VPC Flow Logs capture information about IP traffic flowing to and from network interfaces in your VPC. They are useful for:

- Security analysis and monitoring suspicious traffic
- Troubleshooting connectivity issues
- Compliance and auditing requirements
- Network traffic analysis

Flow logs are sent to CloudWatch Logs for analysis and can be queried using CloudWatch Insights.

## Security Considerations

1. **Private Subnets**: Place all backend resources (databases, app servers) in private subnets
2. **Security Groups**: Configure security groups to restrict traffic between resources
3. **Network ACLs**: Add network ACLs for additional layer of security
4. **VPC Endpoints**: Use VPC endpoints for AWS services to avoid data transfer costs
5. **Flow Logs**: Monitor Flow Logs regularly for unusual traffic patterns

## Clean Up

To destroy all resources:

```bash
terraform destroy
```

**Note**: Destroying the VPC will delete all subnets, route tables, and associated resources.

## Examples

### Example 1: Production VPC with HA
```hcl
vpc_name           = "production-vpc"
vpc_cidr           = "10.0.0.0/16"
environment        = "production"
single_nat_gateway = false  # NAT Gateway per AZ
enable_flow_logs   = true
```

### Example 2: Development VPC (Cost-Optimized)
```hcl
vpc_name           = "dev-vpc"
vpc_cidr           = "10.1.0.0/16"
environment        = "development"
single_nat_gateway = true  # Single NAT Gateway
enable_flow_logs   = false
```

### Example 3: Isolated VPC (No NAT)
```hcl
vpc_name           = "isolated-vpc"
vpc_cidr           = "10.2.0.0/16"
environment        = "test"
enable_nat_gateway = false
enable_flow_logs   = true
```

## Next Steps

After creating your VPC:

1. **Launch EC2 Instances**: Deploy instances in public or private subnets
2. **Create Security Groups**: Define security group rules for your resources
3. **Add Load Balancers**: Set up Application or Network Load Balancers in public subnets
4. **Deploy RDS**: Create RDS databases in private subnets
5. **Configure VPC Endpoints**: Add endpoints for S3, DynamoDB, etc.
6. **Set Up VPN**: Connect on-premises network using VPN Gateway

## Troubleshooting

### Private instances can't access the internet
- Check NAT Gateway is deployed: `enable_nat_gateway = true`
- Verify route table has route to NAT Gateway
- Check security group allows outbound traffic

### High NAT Gateway costs
- Consider using single NAT Gateway: `single_nat_gateway = true`
- Use VPC endpoints for AWS services
- Review data transfer patterns in Flow Logs

### Resources not deploying across AZs
- Check availability zones in your region
- Verify subnet count matches AZ count
- Ensure CIDR blocks don't overlap

## Additional Resources

- [AWS VPC Documentation](https://docs.aws.amazon.com/vpc/)
- [NAT Gateway Pricing](https://aws.amazon.com/vpc/pricing/)
- [VPC Flow Logs](https://docs.aws.amazon.com/vpc/latest/userguide/flow-logs.html)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
