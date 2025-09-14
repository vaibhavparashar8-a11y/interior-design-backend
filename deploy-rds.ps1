# AWS RDS Free Tier Deployment Script (PowerShell)
# This script helps deploy and manage RDS instance within free tier limits

param(
    [Parameter(Position=0)]
    [ValidateSet("deploy", "status", "cleanup")]
    [string]$Action = "deploy"
)

# Configuration
$STACK_NAME = "interior-design-rds"
$TEMPLATE_FILE = "aws-rds-cloudformation.yaml"
$REGION = "us-east-1"

Write-Host "🚀 AWS RDS Free Tier Deployment Script" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Yellow

# Function to check if AWS CLI is installed
function Test-AwsCli {
    try {
        aws --version | Out-Null
        Write-Host "✅ AWS CLI found" -ForegroundColor Green
        return $true
    }
    catch {
        Write-Host "❌ AWS CLI not found. Please install AWS CLI first." -ForegroundColor Red
        Write-Host "Install from: https://aws.amazon.com/cli/"
        return $false
    }
}

# Function to check AWS credentials
function Test-AwsCredentials {
    try {
        aws sts get-caller-identity | Out-Null
        Write-Host "✅ AWS credentials configured" -ForegroundColor Green
        return $true
    }
    catch {
        Write-Host "❌ AWS credentials not configured." -ForegroundColor Red
        Write-Host "Run: aws configure"
        return $false
    }
}

# Function to get user's IP address
function Get-UserIP {
    try {
        $UserIP = Invoke-RestMethod -Uri "https://checkip.amazonaws.com" -TimeoutSec 10
        $UserIP = $UserIP.Trim()
        Write-Host "✅ Your IP address: $UserIP" -ForegroundColor Green
        return $UserIP
    }
    catch {
        Write-Host "❌ Could not determine your IP address" -ForegroundColor Red
        $UserIP = Read-Host "Enter your IP address (format: x.x.x.x)"
        return $UserIP
    }
}

# Function to get database password
function Get-DbPassword {
    Write-Host "Enter database password (8+ characters, include letters and numbers):" -ForegroundColor Yellow
    $SecurePassword = Read-Host -AsSecureString
    $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecurePassword)
    $Password = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($BSTR)
    
    # Validate password
    if ($Password.Length -lt 8) {
        Write-Host "❌ Password must be at least 8 characters" -ForegroundColor Red
        exit 1
    }
    Write-Host "✅ Password accepted" -ForegroundColor Green
    return $Password
}

# Function to deploy CloudFormation stack
function Deploy-Stack {
    param($DbPassword, $UserIP)
    
    Write-Host "🚀 Deploying RDS CloudFormation stack..." -ForegroundColor Yellow
    
    try {
        aws cloudformation create-stack `
            --stack-name $STACK_NAME `
            --template-body "file://$TEMPLATE_FILE" `
            --parameters "ParameterKey=DBPassword,ParameterValue=$DbPassword" "ParameterKey=MyIPAddress,ParameterValue=$UserIP/32" `
            --region $REGION
        
        Write-Host "⏳ Waiting for stack creation to complete (this may take 10-15 minutes)..." -ForegroundColor Yellow
        
        aws cloudformation wait stack-create-complete `
            --stack-name $STACK_NAME `
            --region $REGION
        
        Write-Host "✅ Stack created successfully!" -ForegroundColor Green
        return $true
    }
    catch {
        Write-Host "❌ Failed to deploy stack: $_" -ForegroundColor Red
        return $false
    }
}

# Function to get stack outputs
function Get-StackOutputs {
    Write-Host "📋 Getting stack outputs..." -ForegroundColor Yellow
    
    try {
        $Outputs = aws cloudformation describe-stacks `
            --stack-name $STACK_NAME `
            --region $REGION `
            --query 'Stacks[0].Outputs' `
            --output table
        
        Write-Host $Outputs
        
        # Get specific values for environment variables
        $DbEndpoint = aws cloudformation describe-stacks `
            --stack-name $STACK_NAME `
            --region $REGION `
            --query 'Stacks[0].Outputs[?OutputKey==`DatabaseEndpoint`].OutputValue' `
            --output text
        
        $DbPort = aws cloudformation describe-stacks `
            --stack-name $STACK_NAME `
            --region $REGION `
            --query 'Stacks[0].Outputs[?OutputKey==`DatabasePort`].OutputValue' `
            --output text
        
        return @{
            Endpoint = $DbEndpoint
            Port = $DbPort
        }
    }
    catch {
        Write-Host "❌ Failed to get stack outputs: $_" -ForegroundColor Red
        return $null
    }
}

# Function to create environment file
function New-EnvFile {
    param($DbEndpoint, $DbPort, $DbPassword)
    
    Write-Host "📝 Creating environment configuration file..." -ForegroundColor Yellow
    
    $EnvContent = @"
# AWS RDS Production Environment Variables
# Generated on $(Get-Date)

# RDS Connection Details
RDS_ENDPOINT=$DbEndpoint
RDS_PORT=$DbPort
RDS_USERNAME=interior_admin
RDS_PASSWORD=$DbPassword

# Database URLs for each service
AUTH_DATABASE_URL=jdbc:postgresql://$DbEndpoint`:$DbPort/auth_db?useSSL=true&requireSSL=false
USER_DATABASE_URL=jdbc:postgresql://$DbEndpoint`:$DbPort/user_db?useSSL=true&requireSSL=false
PRODUCT_DATABASE_URL=jdbc:postgresql://$DbEndpoint`:$DbPort/product_db?useSSL=true&requireSSL=false
ORDER_DATABASE_URL=jdbc:postgresql://$DbEndpoint`:$DbPort/order_db?useSSL=true&requireSSL=false

# Connection Pool Settings (Free Tier Optimized)
DB_POOL_MAX_SIZE=3
DB_POOL_MIN_IDLE=1
DB_POOL_CONNECTION_TIMEOUT=30000
DB_POOL_IDLE_TIMEOUT=600000

# AWS Configuration
AWS_REGION=$REGION
"@

    $EnvContent | Out-File -FilePath "aws-rds-production.env" -Encoding UTF8
    Write-Host "✅ Environment file created: aws-rds-production.env" -ForegroundColor Green
}

# Function to show next steps
function Show-NextSteps {
    param($DbEndpoint, $DbPort, $UserIP)
    
    Write-Host "🎉 RDS Instance deployed successfully!" -ForegroundColor Green
    Write-Host "================================================" -ForegroundColor Yellow
    Write-Host "Next Steps:" -ForegroundColor Yellow
    Write-Host "1. Connect to your RDS instance:"
    Write-Host "   psql -h $DbEndpoint -p $DbPort -U interior_admin -d interior_design_main"
    Write-Host ""
    Write-Host "2. Run database setup script:"
    Write-Host "   psql -h $DbEndpoint -p $DbPort -U interior_admin -d interior_design_main -f aws-rds-setup.sql"
    Write-Host ""
    Write-Host "3. Update your application configuration:"
    Write-Host "   - Load environment variables from aws-rds-production.env"
    Write-Host "   - Set spring.profiles.active=aws"
    Write-Host ""
    Write-Host "4. Test connection from your application"
    Write-Host ""
    Write-Host "💰 Cost Monitoring:" -ForegroundColor Yellow
    Write-Host "- Set up billing alerts in AWS Console"
    Write-Host "- Monitor free tier usage regularly"
    Write-Host "- Stop RDS instance when not in use to save hours"
    Write-Host ""
    Write-Host "🔒 Security Notes:" -ForegroundColor Yellow
    Write-Host "- Database is accessible from your IP: $UserIP"
    Write-Host "- Change default passwords in production"
    Write-Host "- Consider using AWS Secrets Manager for credentials"
}

# Function to check free tier usage
function Show-FreeTierUsage {
    Write-Host "📊 Checking free tier usage..." -ForegroundColor Yellow
    Write-Host "Visit AWS Console > Billing > Free Tier to monitor usage"
    Write-Host "Key metrics to watch:"
    Write-Host "- RDS Hours: 750/month limit"
    Write-Host "- RDS Storage: 20GB limit"
    Write-Host "- Backup Storage: 20GB limit"
}

# Function to cleanup (delete stack)
function Remove-Stack {
    Write-Host "⚠️  WARNING: This will delete your RDS instance and ALL DATA!" -ForegroundColor Red
    $Confirm = Read-Host "Are you sure? Type 'DELETE' to confirm"
    
    if ($Confirm -eq "DELETE") {
        Write-Host "🗑️  Deleting CloudFormation stack..." -ForegroundColor Yellow
        try {
            aws cloudformation delete-stack `
                --stack-name $STACK_NAME `
                --region $REGION
            
            Write-Host "⏳ Waiting for deletion to complete..." -ForegroundColor Yellow
            aws cloudformation wait stack-delete-complete `
                --stack-name $STACK_NAME `
                --region $REGION
            
            Write-Host "✅ Stack deleted successfully" -ForegroundColor Green
        }
        catch {
            Write-Host "❌ Failed to delete stack: $_" -ForegroundColor Red
        }
    }
    else {
        Write-Host "❌ Deletion cancelled" -ForegroundColor Yellow
    }
}

# Main script logic
switch ($Action) {
    "deploy" {
        if (-not (Test-AwsCli)) { exit 1 }
        if (-not (Test-AwsCredentials)) { exit 1 }
        
        $UserIP = Get-UserIP
        $DbPassword = Get-DbPassword
        
        if (Deploy-Stack -DbPassword $DbPassword -UserIP $UserIP) {
            $StackInfo = Get-StackOutputs
            if ($StackInfo) {
                New-EnvFile -DbEndpoint $StackInfo.Endpoint -DbPort $StackInfo.Port -DbPassword $DbPassword
                Show-NextSteps -DbEndpoint $StackInfo.Endpoint -DbPort $StackInfo.Port -UserIP $UserIP
            }
        }
    }
    "status" {
        $StackInfo = Get-StackOutputs
        Show-FreeTierUsage
    }
    "cleanup" {
        Remove-Stack
    }
}

Write-Host ""
Write-Host "Script completed!" -ForegroundColor Green