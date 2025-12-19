# Terragrunt Configuration for ETL En Gin

This directory contains Terragrunt configurations for deploying the ETL En Gin application to AWS.

## Directory Structure

```
terragrunt/
├── terragrunt.hcl          # Root configuration
├── prod/                    # Production environment
│   ├── env.hcl             # Environment-specific variables
│   ├── ec2/
│   │   └── terragrunt.hcl
│   ├── redis/
│   │   └── terragrunt.hcl
│   └── monitoring/
│       └── terragrunt.hcl
└── staging/                 # Staging environment (optional)
    ├── env.hcl
    └── ...
```

## Prerequisites

1. AWS CLI configured with appropriate credentials
2. Terraform >= 1.6
3. Terragrunt >= 0.54
4. An existing VPC with public and private subnets
5. An EC2 key pair for SSH access
6. A PostgreSQL RDS instance

## Usage

### Initialize and Plan

```bash
cd terragrunt/prod/ec2
terragrunt init
terragrunt plan
```

### Deploy All Resources

```bash
cd terragrunt/prod
terragrunt run-all apply
```

### Deploy Individual Components

```bash
# Deploy Redis
cd terragrunt/prod/redis
terragrunt apply

# Deploy EC2/ASG
cd terragrunt/prod/ec2
terragrunt apply

# Deploy Monitoring
cd terragrunt/prod/monitoring
terragrunt apply
```

### Destroy Resources

```bash
cd terragrunt/prod
terragrunt run-all destroy
```

## Configuration Variables

Update `env.hcl` in each environment directory with your specific values:

- VPC ID and subnet IDs
- Database credentials
- JWT secret
- Alarm notification email
- AMI ID for your region
