# DevOps Assessment - Terraform Infrastructure

This repository contains Terraform infrastructure code for the DevOps assessment tasks.

## Prerequisites

- Terraform >= 1.10.0
- AWS CLI configured with appropriate credentials
- Access to target AWS account(s)
- terraform-docs installed (`brew install terraform-docs`)

## Project Structure

```
.
├── modules/           # Reusable Terraform modules
│   ├── vpc/          # VPC module
│   ├── ec2/          # EC2 module
│   ├── rds/          # RDS module
│   ├── kms/          # KMS module (Task 2)
│   ├── s3-bucket/    # S3 bucket module (Task 2)
│   ├── secrets-manager/ # Secrets Manager module (Task 2)
│   └── sns/          # SNS module (Task 2)
├── task1/            # Task 1: Infrastructure as Code
├── task2/            # Task 2: Security Implementation
└── .githooks/        # Git hooks for terraform-docs
```

## Required Configuration

Both Task 1 and Task 2 require the following configurations to be updated before deployment:

### 1. Backend Configuration
Update the backend configuration in `task*/backend.tf`:

```hcl
terraform {
  backend "s3" {
    bucket         = "your-terraform-state-bucket"  # Replace with your S3 bucket
    key            = "task1/terraform.tfstate"      # Use task1/ or task2/ accordingly
    region         = "ap-southeast-2"
    dynamodb_table = "your-terraform-state-lock"    # Replace with your DynamoDB table
    encrypt        = true
  }
}
```

### 2. Account Configuration
Update account IDs and role ARNs in `task*/locals.tf`:

```hcl
account_config = {
  dev = {
    account_id = "111111111111"  # Replace with your dev account ID
    role_arn   = "arn:aws:iam::111111111111:role/TerraformRole"
  }
  staging = {
    account_id = "222222222222"  # Replace with your staging account ID
    role_arn   = "arn:aws:iam::222222222222:role/TerraformRole"
  }
  production = {
    account_id = "333333333333"  # Replace with your production account ID
    role_arn   = "arn:aws:iam::333333333333:role/TerraformRole"
  }
}
```

### 3. Environment Variables (Optional)
Review environment-specific variables in `task*/*.tfvars` files. Default values:
- Region: ap-southeast-2 (Sydney)
- VPC CIDR: 10.0.0.0/16 (dev), 10.1.0.0/16 (staging), 10.2.0.0/16 (production)

## Deployment Steps (Same for Both Tasks)

1. Navigate to the task directory:
   ```bash
   cd task1  # or task2
   ```

2. Initialize Terraform:
   ```bash
   terraform init
   ```

3. Create and select workspace for your environment:
   ```bash
   terraform workspace new dev
   terraform workspace select dev
   ```

4. Plan the deployment:
   ```bash
   terraform plan -var-file="dev.tfvars"
   ```

5. Apply the infrastructure:
   ```bash
   terraform apply -var-file="dev.tfvars"
   ```

6. To destroy:
   ```bash
   terraform destroy -var-file="dev.tfvars"
   ```

## Task 1: Infrastructure as Code

### Overview
Implements core AWS infrastructure using Terraform modules with remote state management.

### Requirements Implemented
**VPC Module**: Public/private/database subnets with NAT gateways
**EC2 & RDS**: Instances deployed within VPC with proper networking
**Outputs**: IPs, DNS names, and resource identifiers displayed
**Remote State**: S3 backend with DynamoDB locking
**Variables & Locals**: Reusable module configurations
**Security Groups**: Restrictive traffic rules
**Workspaces**: Multi-environment support

### Components
- **VPC**: 3 AZs, public/private subnets, NAT gateways, Flow Logs
- **EC2**: t3.micro instances in private subnets with SSM access
- **RDS**: MySQL 8.0 database with encryption and automated backups
- **Security Groups**: HTTPS-only ingress, controlled egress rules

## Task 2: AWS Cloud Security

### Overview
Implements comprehensive AWS security infrastructure with advanced monitoring and compliance features.

### Requirements Implemented
**VPC**: Public/private subnets with security groups
**EC2**: Private subnet deployment with least privilege IAM
**Security Groups**: Minimal port access (HTTPS only)
**IAM Roles**: Least privilege principle with SSM + CloudWatch access
**CloudTrail**: API call logging with S3 storage
**Encryption**: EBS, S3, and KMS encryption for all storage
**VPC Flow Logs**: Network traffic monitoring
**CloudWatch Alarms**: Unauthorized action detection
**Secrets Manager**: Secure credential storage

### Security Features
- **CloudTrail**: API logging to S3 with CloudWatch integration
- **VPC Flow Logs**: Network traffic logging to CloudWatch
- **KMS**: Master key for all encryption operations
- **IAM Least Privilege**: Minimal permission roles
- **Secrets Manager**: Secure credential storage
- **CloudWatch Alarms**: Security event monitoring (unauthorized API calls, root usage)
- **EBS Default Encryption**: Account-level encryption
- **S3 Security**: Versioning, lifecycle policies, public access blocking

### Security-Specific Outputs
- KMS key details
- CloudTrail configuration
- Security S3 buckets
- CloudWatch alarm names
- Security feature status summary

## Security Best Practices

- Private subnet deployment with minimal security group access
- IAM least privilege roles (SSM + CloudWatch only)
- All storage encrypted with customer-managed KMS keys
- CloudTrail API logging with CloudWatch alarms for unauthorized actions
- VPC Flow Logs for network monitoring
- AWS Secrets Manager for credential storage
- S3 public access blocking and TLS enforcement

## Assumptions and Design Choices

- Region: ap-southeast-2 (Sydney) for latency and compliance
- 3 AZ deployment for high availability using terraform-aws-modules
- CloudWatch Logs for VPC Flow Logs (simpler configuration than S3)
- Customer-managed KMS keys for full encryption control
- Terraform workspaces for environment separation
- Cost optimization in dev (single NAT, smaller instances)
- Private subnets for all compute resources to reduce attack surface

## Workspace Management

The infrastructure uses Terraform workspaces to manage multiple environments:

- **dev** - Development environment with cost-optimized settings
- **staging** - Production-like environment for testing
- **production** - Full production environment with HA configuration

## Module Documentation

Each module includes auto-generated documentation:
- `modules/vpc/README.md` - VPC module with networking components
- `modules/ec2/README.md` - EC2 instances with security groups
- `modules/rds/README.md` - RDS database instances
- `modules/kms/README.md` - KMS key management (Task 2)
- `modules/s3-bucket/README.md` - S3 bucket with security policies (Task 2)
- `modules/secrets-manager/README.md` - Secrets Manager integration (Task 2)
- `modules/sns/README.md` - SNS topic for notifications (Task 2)

Documentation is automatically updated via git pre-commit hooks using terraform-docs.

## Important Notes

1. **State Management**: Always use remote state with S3 and DynamoDB locking
2. **Credentials**: Never commit AWS credentials or sensitive data
3. **Tagging**: All resources are tagged with Environment, Project, Owner, and ManagedBy
4. **Region**: Default region is ap-southeast-2, update if deploying elsewhere
5. **Costs**: NAT gateways and RDS instances incur ongoing costs
