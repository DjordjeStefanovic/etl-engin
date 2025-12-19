#!/bin/bash
# ETL En Gin Deployment Script for AWS
# This script builds and deploys the application to AWS EC2 instances

set -e

# Configuration
APP_NAME="etl-en-gin"
BUILD_DIR="target"
JAR_NAME="${APP_NAME}.jar"
S3_BUCKET="${S3_BUCKET:-etl-en-gin-deployments}"
ENVIRONMENT="${ENVIRONMENT:-prod}"
AWS_REGION="${AWS_REGION:-us-east-1}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

echo_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

echo_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check prerequisites
check_prerequisites() {
    echo_info "Checking prerequisites..."
    
    command -v aws >/dev/null 2>&1 || { echo_error "AWS CLI is required but not installed. Aborting."; exit 1; }
    command -v jq >/dev/null 2>&1 || { echo_error "jq is required but not installed. Aborting."; exit 1; }
    
    # Check AWS credentials
    aws sts get-caller-identity &>/dev/null || { echo_error "AWS credentials not configured. Run 'aws configure'. Aborting."; exit 1; }
    
    echo_info "Prerequisites check passed"
}

# Build the application
build_application() {
    echo_info "Building application..."
    
    # Clean and build with Maven
    ./mvnw -Pprod clean verify -DskipTests
    
    if [ ! -f "${BUILD_DIR}/${APP_NAME}-0.0.1-SNAPSHOT.jar" ]; then
        echo_error "Build failed - JAR file not found"
        exit 1
    fi
    
    # Rename JAR to simpler name
    cp "${BUILD_DIR}/${APP_NAME}-0.0.1-SNAPSHOT.jar" "${BUILD_DIR}/${JAR_NAME}"
    
    echo_info "Build completed successfully"
}

# Upload to S3
upload_to_s3() {
    echo_info "Uploading JAR to S3..."
    
    VERSION=$(date +%Y%m%d-%H%M%S)
    S3_PATH="s3://${S3_BUCKET}/${APP_NAME}/${ENVIRONMENT}"
    
    # Upload versioned JAR
    aws s3 cp "${BUILD_DIR}/${JAR_NAME}" "${S3_PATH}/${JAR_NAME}-${VERSION}" \
        --region "${AWS_REGION}" \
        --metadata "version=${VERSION},environment=${ENVIRONMENT}"
    
    # Upload as latest
    aws s3 cp "${BUILD_DIR}/${JAR_NAME}" "${S3_PATH}/${JAR_NAME}" \
        --region "${AWS_REGION}" \
        --metadata "version=${VERSION},environment=${ENVIRONMENT}"
    
    echo_info "Upload completed: ${S3_PATH}/${JAR_NAME}"
    echo_info "Versioned: ${S3_PATH}/${JAR_NAME}-${VERSION}"
}

# Deploy to EC2 instances via SSM
deploy_to_ec2() {
    echo_info "Deploying to EC2 instances..."
    
    # Get ASG name
    ASG_NAME="${APP_NAME}-${ENVIRONMENT}-asg"
    
    # Get instance IDs from ASG
    INSTANCE_IDS=$(aws autoscaling describe-auto-scaling-groups \
        --auto-scaling-group-names "${ASG_NAME}" \
        --region "${AWS_REGION}" \
        --query "AutoScalingGroups[0].Instances[?HealthStatus=='Healthy'].InstanceId" \
        --output text)
    
    if [ -z "$INSTANCE_IDS" ]; then
        echo_error "No healthy instances found in ASG: ${ASG_NAME}"
        exit 1
    fi
    
    echo_info "Found instances: ${INSTANCE_IDS}"
    
    # Create deployment script
    DEPLOY_SCRIPT="
#!/bin/bash
set -e

echo 'Downloading new version...'
aws s3 cp s3://${S3_BUCKET}/${APP_NAME}/${ENVIRONMENT}/${JAR_NAME} /tmp/${JAR_NAME}

echo 'Stopping application...'
sudo systemctl stop ${APP_NAME} || true

echo 'Backing up current version...'
sudo cp /opt/${APP_NAME}/${JAR_NAME} /opt/${APP_NAME}/${JAR_NAME}.backup || true

echo 'Installing new version...'
sudo mv /tmp/${JAR_NAME} /opt/${APP_NAME}/${JAR_NAME}
sudo chown etlapp:etlapp /opt/${APP_NAME}/${JAR_NAME}

echo 'Starting application...'
sudo systemctl start ${APP_NAME}

echo 'Waiting for health check...'
sleep 30

if sudo systemctl is-active --quiet ${APP_NAME}; then
    echo 'Deployment successful!'
    exit 0
else
    echo 'Application failed to start, rolling back...'
    sudo cp /opt/${APP_NAME}/${JAR_NAME}.backup /opt/${APP_NAME}/${JAR_NAME}
    sudo systemctl start ${APP_NAME}
    exit 1
fi
"
    
    # Deploy to each instance
    for INSTANCE_ID in $INSTANCE_IDS; do
        echo_info "Deploying to instance: ${INSTANCE_ID}"
        
        COMMAND_ID=$(aws ssm send-command \
            --instance-ids "${INSTANCE_ID}" \
            --document-name "AWS-RunShellScript" \
            --parameters "commands=[\"${DEPLOY_SCRIPT}\"]" \
            --region "${AWS_REGION}" \
            --query "Command.CommandId" \
            --output text)
        
        echo_info "Waiting for deployment on ${INSTANCE_ID}..."
        aws ssm wait command-executed \
            --command-id "${COMMAND_ID}" \
            --instance-id "${INSTANCE_ID}" \
            --region "${AWS_REGION}"
        
        # Get command result
        STATUS=$(aws ssm get-command-invocation \
            --command-id "${COMMAND_ID}" \
            --instance-id "${INSTANCE_ID}" \
            --region "${AWS_REGION}" \
            --query "Status" \
            --output text)
        
        if [ "$STATUS" == "Success" ]; then
            echo_info "✓ Deployment successful on ${INSTANCE_ID}"
        else
            echo_error "✗ Deployment failed on ${INSTANCE_ID}"
            exit 1
        fi
    done
    
    echo_info "Deployment completed on all instances"
}

# Verify deployment
verify_deployment() {
    echo_info "Verifying deployment..."
    
    # Get ALB DNS name
    ALB_DNS=$(aws elbv2 describe-load-balancers \
        --names "${APP_NAME}-${ENVIRONMENT}-alb" \
        --region "${AWS_REGION}" \
        --query "LoadBalancers[0].DNSName" \
        --output text 2>/dev/null || echo "")
    
    if [ -z "$ALB_DNS" ]; then
        echo_warn "Could not find ALB DNS name"
        return 0
    fi
    
    echo_info "Checking health endpoint: http://${ALB_DNS}/management/health"
    
    # Wait for health check
    RETRY_COUNT=0
    MAX_RETRIES=10
    
    while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
        HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "http://${ALB_DNS}/management/health" || echo "000")
        
        if [ "$HTTP_CODE" == "200" ]; then
            echo_info "✓ Application is healthy!"
            return 0
        fi
        
        echo_warn "Health check returned ${HTTP_CODE}, retrying... ($((RETRY_COUNT+1))/${MAX_RETRIES})"
        sleep 10
        RETRY_COUNT=$((RETRY_COUNT+1))
    done
    
    echo_error "Health check failed after ${MAX_RETRIES} attempts"
    exit 1
}

# Main deployment flow
main() {
    echo_info "Starting deployment for ${APP_NAME} (${ENVIRONMENT})"
    echo_info "Region: ${AWS_REGION}"
    echo_info "S3 Bucket: ${S3_BUCKET}"
    echo ""
    
    check_prerequisites
    build_application
    upload_to_s3
    deploy_to_ec2
    verify_deployment
    
    echo ""
    echo_info "========================================="
    echo_info "Deployment completed successfully! 🎉"
    echo_info "========================================="
}

# Run main function
main "$@"
