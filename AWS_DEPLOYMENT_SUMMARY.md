# AWS Deployment Setup Summary

## Created Files

### Terraform Modules (terraform/)

- `versions.tf` - Terraform and provider configuration
- `variables.tf` - Common variables for all modules
- `modules/ec2/` - EC2, ASG, ALB infrastructure
  - `main.tf` - Security groups, IAM roles, ALB, ASG configuration
  - `variables.tf` - Module input variables
  - `outputs.tf` - Module outputs (ALB DNS, ASG name, etc.)
  - `user_data.sh` - EC2 instance initialization script
- `modules/redis/` - AWS ElastiCache Redis
  - `main.tf` - ElastiCache replication group, security groups
  - `variables.tf` - Module input variables
  - `outputs.tf` - Redis endpoint and connection info
- `modules/monitoring/` - CloudWatch monitoring and alarms
  - `main.tf` - CloudWatch alarms, SNS topics, dashboard
  - `variables.tf` - Module input variables
  - `outputs.tf` - SNS topic and dashboard info

### Terragrunt Configuration (terragrunt/)

- `README.md` - Terragrunt usage documentation
- `terragrunt.hcl` - Root configuration with S3 backend
- `prod/` - Production environment
  - `env.hcl` - Environment-specific variables
  - `redis/terragrunt.hcl` - Redis deployment config
  - `ec2/terragrunt.hcl` - EC2/ASG deployment config
  - `monitoring/terragrunt.hcl` - Monitoring deployment config

### Application Updates

- `src/main/resources/config/application-prod.yml` - Updated with:
  - Environment variable support for database configuration
  - AWS ElastiCache Redis configuration
  - JWT secret from environment variables
  - Enhanced Hikari connection pool settings
  - JSON logging enabled

### Deployment Scripts

- `scripts/deploy-aws.sh` - Automated deployment script

### Documentation

- `README.md` - Updated with comprehensive AWS deployment section

## Infrastructure Components

### 1. Network Layer

- Application Load Balancer (ALB) in public subnets
- EC2 instances in private subnets
- Security groups for ALB and application instances

### 2. Compute Layer

- Auto Scaling Group (2-4 instances)
- EC2 instances with Java 25 (Amazon Corretto)
- CloudWatch Agent for metrics collection
- Target tracking auto-scaling (CPU and request count)

### 3. Cache Layer

- AWS ElastiCache Redis 7.1
- Single-node or multi-AZ configuration
- Automatic backups and maintenance windows
- Transit encryption enabled

### 4. Monitoring Layer

CloudWatch alarms for:

- CPU utilization (>80%)
- Memory usage (>85%)
- Disk usage (>90%)
- 5XX error rates (>10/min)
- High response times (>2s)
- Unhealthy hosts
- Request anomaly detection

### 5. IAM & Security

- EC2 instance profile with permissions for:
  - CloudWatch Logs and Metrics
  - SSM Parameter Store
  - Systems Manager (for remote management)
- Security groups with least privilege access

## Next Steps

1. **Prepare AWS Account:**
   - Create or identify VPC and subnets
   - Create EC2 key pair
   - Create RDS PostgreSQL database
   - Configure AWS CLI credentials

2. **Update Configuration:**
   - Edit `terragrunt/prod/env.hcl` with your values
   - Set environment variables for secrets (DB_PASSWORD, JWT_SECRET)

3. **Deploy Infrastructure:**

   ```bash
   cd terragrunt/prod
   terragrunt run-all apply
   ```

4. **Deploy Application:**

   ```bash
   bash scripts/deploy-aws.sh
   ```

5. **Verify:**
   - Check ALB health checks
   - Access application via ALB DNS
   - Review CloudWatch metrics and alarms
   - Confirm SNS email subscription

## Environment Variables Required

Set these before running Terragrunt:

```bash
export DB_ENDPOINT="your-rds-endpoint:5432"
export DB_USERNAME="etlengin"
export DB_PASSWORD="your-secure-password"
export JWT_SECRET="$(openssl rand -base64 64)"
export AWS_REGION="us-east-1"
```

## Cost Estimate (Monthly)

Approximate AWS costs for production environment:

- ALB: ~$25
- EC2 (2x t3.medium): ~$60
- ElastiCache (t3.micro): ~$15
- Data transfer: ~$10-50
- CloudWatch: ~$5-10
- **Total: ~$115-160/month**

(Prices may vary by region and usage)
