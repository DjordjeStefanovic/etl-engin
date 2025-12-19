# Environment-specific configuration for Production

locals {
  environment  = "prod"
  project_name = "etl-en-gin"
  aws_region   = "us-east-1"
  
  # Network configuration
  vpc_id             = "vpc-xxxxxxxxxxxxx"  # Replace with your VPC ID
  private_subnet_ids = [
    "subnet-xxxxxxxxxxxxx",  # Replace with your private subnet IDs
    "subnet-yyyyyyyyyyyyy",
  ]
  public_subnet_ids = [
    "subnet-zzzzzzzzzzzzz",  # Replace with your public subnet IDs
    "subnet-aaaaaaaaaaaaaa",
  ]
  
  # EC2 configuration
  instance_type    = "t3.medium"
  ami_id           = "ami-xxxxxxxxxxxxx"  # Amazon Linux 2023 with Java 25
  key_name         = "etl-en-gin-prod"    # Your EC2 key pair name
  min_size         = 2
  max_size         = 4
  desired_capacity = 2
  
  # Redis configuration
  redis_node_type       = "cache.t3.micro"
  redis_num_nodes       = 1
  redis_engine_version  = "7.1"
  
  # Monitoring configuration
  alarm_email = "your-email@example.com"  # Replace with your email
  
  # Common tags
  tags = {
    Environment = "prod"
    Project     = "etl-en-gin"
    ManagedBy   = "Terragrunt"
    Owner       = "Mr. Dj"
  }
}
