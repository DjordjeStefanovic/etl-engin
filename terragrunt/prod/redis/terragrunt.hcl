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
  source = "../../../terraform/modules/redis"
}

# Module inputs
inputs = {
  environment        = local.env_vars.locals.environment
  project_name       = local.env_vars.locals.project_name
  vpc_id             = local.env_vars.locals.vpc_id
  private_subnet_ids = local.env_vars.locals.private_subnet_ids
  
  # Redis configuration
  node_type            = local.env_vars.locals.redis_node_type
  num_cache_nodes      = local.env_vars.locals.redis_num_nodes
  engine_version       = local.env_vars.locals.redis_engine_version
  
  # Initially empty - will be populated after EC2 module is created
  allowed_security_group_ids = []
  
  tags = local.env_vars.locals.tags
}

# Dependencies
dependencies {
  paths = []
}
