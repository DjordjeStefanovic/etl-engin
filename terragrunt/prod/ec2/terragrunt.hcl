# Include root configuration
include "root" {
  path = find_in_parent_folders()
}

# Include environment configuration
locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
}

# Terraform module source
terraform {
  source = "../../../terraform/modules/ec2"
}

# Get outputs from Redis module
dependency "redis" {
  config_path = "../redis"
  
  mock_outputs = {
    redis_endpoint          = "mock-redis.cache.amazonaws.com"
    redis_port              = 6379
    redis_connection_string = "redis://mock-redis.cache.amazonaws.com:6379"
    redis_security_group_id = "sg-mock"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

# Module inputs
inputs = {
  environment        = local.env_vars.locals.environment
  project_name       = local.env_vars.locals.project_name
  vpc_id             = local.env_vars.locals.vpc_id
  private_subnet_ids = local.env_vars.locals.private_subnet_ids
  public_subnet_ids  = local.env_vars.locals.public_subnet_ids
  
  # EC2 configuration
  instance_type    = local.env_vars.locals.instance_type
  ami_id           = local.env_vars.locals.ami_id
  key_name         = local.env_vars.locals.key_name
  min_size         = local.env_vars.locals.min_size
  max_size         = local.env_vars.locals.max_size
  desired_capacity = local.env_vars.locals.desired_capacity
  
  # Redis connection from dependency
  redis_endpoint = dependency.redis.outputs.redis_endpoint
  
  # Database configuration - store these in AWS Secrets Manager or SSM Parameter Store
  db_endpoint = get_env("DB_ENDPOINT", "db.example.com:5432")
  db_username = get_env("DB_USERNAME", "etlengin")
  db_password = get_env("DB_PASSWORD", "changeme")
  
  # JWT secret - store in AWS Secrets Manager or SSM Parameter Store
  jwt_secret = get_env("JWT_SECRET", "changeme")
  
  tags = local.env_vars.locals.tags
}

# Dependencies
dependencies {
  paths = ["../redis"]
}
