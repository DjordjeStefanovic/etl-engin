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
  source = "../../../terraform/modules/monitoring"
}

# Get outputs from EC2 module
dependency "ec2" {
  config_path = "../ec2"
  
  mock_outputs = {
    alb_arn            = "arn:aws:elasticloadbalancing:us-east-1:123456789012:loadbalancer/app/mock-alb/1234567890abcdef"
    target_group_arn   = "targetgroup/mock-tg/1234567890abcdef"
    asg_name           = "mock-asg"
    alb_dns_name       = "mock-alb.us-east-1.elb.amazonaws.com"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

# Module inputs
inputs = {
  environment = local.env_vars.locals.environment
  project_name = local.env_vars.locals.project_name
  
  # ALB and ASG from EC2 module
  alb_arn           = dependency.ec2.outputs.alb_arn
  target_group_arn  = dependency.ec2.outputs.target_group_arn
  asg_name          = dependency.ec2.outputs.asg_name
  
  # Monitoring configuration
  alarm_email = local.env_vars.locals.alarm_email
  
  # Thresholds (use defaults or customize)
  cpu_threshold          = 80
  memory_threshold       = 85
  disk_threshold         = 90
  error_rate_threshold   = 10
  response_time_threshold = 2
  
  tags = local.env_vars.locals.tags
}

# Dependencies
dependencies {
  paths = ["../ec2"]
}
