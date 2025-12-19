#!/bin/bash
set -e

# Update system
yum update -y

# Install Java 25 (Amazon Corretto)
yum install -y java-25-amazon-corretto-devel

# Install CloudWatch Agent
wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
rpm -U ./amazon-cloudwatch-agent.rpm
rm -f ./amazon-cloudwatch-agent.rpm

# Create application user
useradd -m -s /bin/bash etlapp

# Create application directory
mkdir -p /opt/etl-en-gin
chown etlapp:etlapp /opt/etl-en-gin

# Create logs directory
mkdir -p /var/log/etl-en-gin
chown etlapp:etlapp /var/log/etl-en-gin

# Download application JAR from S3 (you'll need to upload it first)
# aws s3 cp s3://your-bucket/${project_name}/${environment}/etl-en-gin.jar /opt/etl-en-gin/etl-en-gin.jar
# For now, you'll need to deploy the JAR manually or via CI/CD

# Create application configuration
cat > /opt/etl-en-gin/application.properties <<EOF
server.port=${app_port}
spring.profiles.active=prod

# Database configuration
spring.datasource.url=jdbc:postgresql://${db_endpoint}/etlengin
spring.datasource.username=${db_username}
spring.datasource.password=${db_password}

# Redis configuration
jhipster.cache.redis.server=redis://${redis_endpoint}
jhipster.cache.redis.cluster=false

# JWT configuration
jhipster.security.authentication.jwt.base64-secret=${jwt_secret}
EOF

chown etlapp:etlapp /opt/etl-en-gin/application.properties
chmod 600 /opt/etl-en-gin/application.properties

# Create systemd service
cat > /etc/systemd/system/etl-en-gin.service <<'EOF'
[Unit]
Description=ETL En Gin Application
After=network.target

[Service]
Type=simple
User=etlapp
Group=etlapp
WorkingDirectory=/opt/etl-en-gin
ExecStart=/usr/bin/java -Xms512m -Xmx2g -jar /opt/etl-en-gin/etl-en-gin.jar --spring.config.location=/opt/etl-en-gin/application.properties
Restart=always
RestartSec=10
StandardOutput=append:/var/log/etl-en-gin/application.log
StandardError=append:/var/log/etl-en-gin/error.log

[Install]
WantedBy=multi-user.target
EOF

# Configure CloudWatch Agent
cat > /opt/aws/amazon-cloudwatch-agent/etc/cloudwatch-config.json <<EOF
{
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/etl-en-gin/application.log",
            "log_group_name": "/aws/ec2/${project_name}/${environment}/application",
            "log_stream_name": "{instance_id}"
          },
          {
            "file_path": "/var/log/etl-en-gin/error.log",
            "log_group_name": "/aws/ec2/${project_name}/${environment}/error",
            "log_stream_name": "{instance_id}"
          }
        ]
      }
    }
  },
  "metrics": {
    "namespace": "${project_name}/${environment}",
    "metrics_collected": {
      "cpu": {
        "measurement": [
          {"name": "cpu_usage_idle", "rename": "CPU_IDLE", "unit": "Percent"},
          {"name": "cpu_usage_iowait", "rename": "CPU_IOWAIT", "unit": "Percent"}
        ],
        "totalcpu": false
      },
      "disk": {
        "measurement": [
          {"name": "used_percent", "rename": "DISK_USED", "unit": "Percent"}
        ],
        "resources": ["*"]
      },
      "mem": {
        "measurement": [
          {"name": "mem_used_percent", "rename": "MEM_USED", "unit": "Percent"}
        ]
      }
    }
  }
}
EOF

# Start CloudWatch Agent
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config \
  -m ec2 \
  -s \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/cloudwatch-config.json

# Note: The application service will be started after JAR deployment
# systemctl daemon-reload
# systemctl enable etl-en-gin
# systemctl start etl-en-gin
