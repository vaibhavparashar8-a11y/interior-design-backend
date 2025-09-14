#!/bin/bash

# AWS RDS Free Tier Deployment Script
# This script helps deploy and manage RDS instance within free tier limits

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="interior-design-rds"
TEMPLATE_FILE="aws-rds-cloudformation.yaml"
REGION="us-east-1"

echo -e "${GREEN}🚀 AWS RDS Free Tier Deployment Script${NC}"
echo -e "${YELLOW}================================================${NC}"

# Function to check if AWS CLI is installed
check_aws_cli() {
    if ! command -v aws &> /dev/null; then
        echo -e "${RED}❌ AWS CLI not found. Please install AWS CLI first.${NC}"
        echo "Install from: https://aws.amazon.com/cli/"
        exit 1
    fi
    echo -e "${GREEN}✅ AWS CLI found${NC}"
}

# Function to check AWS credentials
check_aws_credentials() {
    if ! aws sts get-caller-identity &> /dev/null; then
        echo -e "${RED}❌ AWS credentials not configured.${NC}"
        echo "Run: aws configure"
        exit 1
    fi
    echo -e "${GREEN}✅ AWS credentials configured${NC}"
}

# Function to get user's IP address
get_user_ip() {
    USER_IP=$(curl -s https://checkip.amazonaws.com)
    if [ -z "$USER_IP" ]; then
        echo -e "${RED}❌ Could not determine your IP address${NC}"
        read -p "Enter your IP address (format: x.x.x.x): " USER_IP
    fi
    echo -e "${GREEN}✅ Your IP address: $USER_IP${NC}"
}

# Function to get database password
get_db_password() {
    echo -e "${YELLOW}Enter database password (8+ characters, include letters and numbers):${NC}"
    read -s DB_PASSWORD
    echo
    
    # Validate password
    if [ ${#DB_PASSWORD} -lt 8 ]; then
        echo -e "${RED}❌ Password must be at least 8 characters${NC}"
        exit 1
    fi
    echo -e "${GREEN}✅ Password accepted${NC}"
}

# Function to deploy CloudFormation stack
deploy_stack() {
    echo -e "${YELLOW}🚀 Deploying RDS CloudFormation stack...${NC}"
    
    aws cloudformation create-stack \
        --stack-name $STACK_NAME \
        --template-body file://$TEMPLATE_FILE \
        --parameters \
            ParameterKey=DBPassword,ParameterValue=$DB_PASSWORD \
            ParameterKey=MyIPAddress,ParameterValue=$USER_IP/32 \
        --region $REGION
    
    echo -e "${YELLOW}⏳ Waiting for stack creation to complete (this may take 10-15 minutes)...${NC}"
    
    aws cloudformation wait stack-create-complete \
        --stack-name $STACK_NAME \
        --region $REGION
    
    echo -e "${GREEN}✅ Stack created successfully!${NC}"
}

# Function to get stack outputs
get_stack_outputs() {
    echo -e "${YELLOW}📋 Getting stack outputs...${NC}"
    
    OUTPUTS=$(aws cloudformation describe-stacks \
        --stack-name $STACK_NAME \
        --region $REGION \
        --query 'Stacks[0].Outputs' \
        --output table)
    
    echo "$OUTPUTS"
    
    # Get specific values for environment variables
    DB_ENDPOINT=$(aws cloudformation describe-stacks \
        --stack-name $STACK_NAME \
        --region $REGION \
        --query 'Stacks[0].Outputs[?OutputKey==`DatabaseEndpoint`].OutputValue' \
        --output text)
    
    DB_PORT=$(aws cloudformation describe-stacks \
        --stack-name $STACK_NAME \
        --region $REGION \
        --query 'Stacks[0].Outputs[?OutputKey==`DatabasePort`].OutputValue' \
        --output text)
}

# Function to create environment file
create_env_file() {
    echo -e "${YELLOW}📝 Creating environment configuration file...${NC}"
    
    cat > aws-rds-production.env << EOF
# AWS RDS Production Environment Variables
# Generated on $(date)

# RDS Connection Details
RDS_ENDPOINT=$DB_ENDPOINT
RDS_PORT=$DB_PORT
RDS_USERNAME=interior_admin
RDS_PASSWORD=$DB_PASSWORD

# Database URLs for each service
AUTH_DATABASE_URL=jdbc:postgresql://$DB_ENDPOINT:$DB_PORT/auth_db?useSSL=true&requireSSL=false
USER_DATABASE_URL=jdbc:postgresql://$DB_ENDPOINT:$DB_PORT/user_db?useSSL=true&requireSSL=false
PRODUCT_DATABASE_URL=jdbc:postgresql://$DB_ENDPOINT:$DB_PORT/product_db?useSSL=true&requireSSL=false
ORDER_DATABASE_URL=jdbc:postgresql://$DB_ENDPOINT:$DB_PORT/order_db?useSSL=true&requireSSL=false

# Connection Pool Settings (Free Tier Optimized)
DB_POOL_MAX_SIZE=3
DB_POOL_MIN_IDLE=1
DB_POOL_CONNECTION_TIMEOUT=30000
DB_POOL_IDLE_TIMEOUT=600000

# AWS Configuration
AWS_REGION=$REGION
EOF

    echo -e "${GREEN}✅ Environment file created: aws-rds-production.env${NC}"
}

# Function to show next steps
show_next_steps() {
    echo -e "${GREEN}🎉 RDS Instance deployed successfully!${NC}"
    echo -e "${YELLOW}================================================${NC}"
    echo -e "${YELLOW}Next Steps:${NC}"
    echo "1. Connect to your RDS instance:"
    echo "   psql -h $DB_ENDPOINT -p $DB_PORT -U interior_admin -d interior_design_main"
    echo ""
    echo "2. Run database setup script:"
    echo "   psql -h $DB_ENDPOINT -p $DB_PORT -U interior_admin -d interior_design_main -f aws-rds-setup.sql"
    echo ""
    echo "3. Update your application configuration:"
    echo "   - Load environment variables from aws-rds-production.env"
    echo "   - Set spring.profiles.active=aws"
    echo ""
    echo "4. Test connection from your application"
    echo ""
    echo -e "${YELLOW}💰 Cost Monitoring:${NC}"
    echo "- Set up billing alerts in AWS Console"
    echo "- Monitor free tier usage regularly"
    echo "- Stop RDS instance when not in use to save hours"
    echo ""
    echo -e "${YELLOW}🔒 Security Notes:${NC}"
    echo "- Database is accessible from your IP: $USER_IP"
    echo "- Change default passwords in production"
    echo "- Consider using AWS Secrets Manager for credentials"
}

# Function to check free tier usage
check_free_tier_usage() {
    echo -e "${YELLOW}📊 Checking free tier usage...${NC}"
    echo "Visit AWS Console > Billing > Free Tier to monitor usage"
    echo "Key metrics to watch:"
    echo "- RDS Hours: 750/month limit"
    echo "- RDS Storage: 20GB limit"
    echo "- Backup Storage: 20GB limit"
}

# Function to cleanup (delete stack)
cleanup_stack() {
    echo -e "${RED}⚠️  WARNING: This will delete your RDS instance and ALL DATA!${NC}"
    read -p "Are you sure? Type 'DELETE' to confirm: " CONFIRM
    
    if [ "$CONFIRM" = "DELETE" ]; then
        echo -e "${YELLOW}🗑️  Deleting CloudFormation stack...${NC}"
        aws cloudformation delete-stack \
            --stack-name $STACK_NAME \
            --region $REGION
        
        echo -e "${YELLOW}⏳ Waiting for deletion to complete...${NC}"
        aws cloudformation wait stack-delete-complete \
            --stack-name $STACK_NAME \
            --region $REGION
        
        echo -e "${GREEN}✅ Stack deleted successfully${NC}"
    else
        echo -e "${YELLOW}❌ Deletion cancelled${NC}"
    fi
}

# Main script logic
case "${1:-deploy}" in
    "deploy")
        check_aws_cli
        check_aws_credentials
        get_user_ip
        get_db_password
        deploy_stack
        get_stack_outputs
        create_env_file
        show_next_steps
        ;;
    "status")
        get_stack_outputs
        check_free_tier_usage
        ;;
    "cleanup")
        cleanup_stack
        ;;
    *)
        echo "Usage: $0 [deploy|status|cleanup]"
        echo "  deploy  - Deploy new RDS instance"
        echo "  status  - Check current deployment status"
        echo "  cleanup - Delete RDS instance (WARNING: destroys data)"
        exit 1
        ;;
esac