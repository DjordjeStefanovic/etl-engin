# Root Terragrunt Configuration

locals {
  # Load AWS region from environment variable or default
  aws_region = get_env("AWS_REGION", "us-east-1")
}

# Generate AWS provider block
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region = "${local.aws_region}"
}
EOF
}

# Configure remote state in S3 with DynamoDB locking
remote_state {
  backend = "s3"
  
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  
  config = {
    bucket         = "etl-en-gin-terraform-state-${get_aws_account_id()}"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = local.aws_region
    encrypt        = true
    dynamodb_table = "etl-en-gin-terraform-locks"
    
    s3_bucket_tags = {
      Name        = "ETL En Gin Terraform State"
      Environment = "All"
      ManagedBy   = "Terragrunt"
    }
    
    dynamodb_table_tags = {
      Name        = "ETL En Gin Terraform Locks"
      Environment = "All"
      ManagedBy   = "Terragrunt"
    }
  }
}

# Configure Terraform settings
terraform {
  extra_arguments "common_vars" {
    commands = get_terraform_commands_that_need_vars()
  }
  
  extra_arguments "retry_lock" {
    commands = get_terraform_commands_that_need_locking()
    
    arguments = [
      "-lock-timeout=20m"
    ]
  }
}
