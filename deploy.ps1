#Requires -Version 5.1
<#
.SYNOPSIS
    Deploy TP7 on AWS ECS Fargate with ALB and Auto Scaling.
.DESCRIPTION
    This script creates/updates the ECS Cluster, Task Definition,
    Application Load Balancer, ECS Service, and Auto Scaling.
#>

$ErrorActionPreference = "Stop"
$AWS_REGION = "us-east-1"
$PROJECT = "tp7"
$ACCOUNT_ID = "312587932570"
$ECR_IMAGE = "$ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/tp7-app:latest"

Write-Host "=== TP7 ECS Deployment Script ===" -ForegroundColor Cyan
Write-Host "Region: $AWS_REGION"
Write-Host "Account: $ACCOUNT_ID"

# --- 1. Ensure ECR image exists ---
Write-Host "`n[1/7] Checking ECR image..." -ForegroundColor Yellow
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin "$ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com" 2>$null
$IMAGE_EXISTS = aws ecr describe-images --repository-name tp7-app --image-ids imageTag=latest --region $AWS_REGION 2>$null
if (-not $IMAGE_EXISTS) {
    Write-Host "Image not found in ECR. Building and pushing..."
    docker build -t tp7-app .
    docker tag tp7-app:latest $ECR_IMAGE
    docker push $ECR_IMAGE
} else {
    Write-Host "Image found in ECR."
}

# --- 2. Create CloudWatch Log Group ---
Write-Host "`n[2/7] Creating CloudWatch Log Group..." -ForegroundColor Yellow
aws logs create-log-group --log-group-name /ecs/tp7-app --region $AWS_REGION 2>$null
Write-Host "Log group ready (or already exists)."

# --- 3. Create/Update Task Definition ---
Write-Host "`n[3/7] Registering Task Definition..." -ForegroundColor Yellow
aws ecs register-task-definition --cli-input-json file://task-definition.json --region $AWS_REGION | Out-Null
Write-Host "Task Definition registered."

# --- 4. Create ECS Cluster ---
Write-Host "`n[4/7] Creating ECS Cluster..." -ForegroundColor Yellow
aws ecs create-cluster --cluster-name $PROJECT --region $AWS_REGION --settings name=containerInsights,value=enabled 2>$null | Out-Null
Write-Host "Cluster ready."

# --- 5. Get Default VPC and Subnets ---
Write-Host "`n[5/7] Discovering VPC and Subnets..." -ForegroundColor Yellow
$VPC_ID = (aws ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text --region $AWS_REGION)
$SUBNETS = (aws ec2 describe-subnets --filters Name=vpc-id,Values=$VPC_ID --query 'Subnets[*].SubnetId' --output text --region $AWS_REGION)
$SUBNET_LIST = $SUBNETS -split "\s+"
Write-Host "VPC: $VPC_ID"
Write-Host "Subnets: $SUBNETS"

# Create Security Group for ALB
$ALB_SG = (aws ec2 describe-security-groups --filters Name=group-name,Values=tp7-alb-sg --query 'SecurityGroups[0].GroupId' --output text --region $AWS_REGION)
if ($ALB_SG -eq "None" -or -not $ALB_SG) {
    $ALB_SG = (aws ec2 create-security-group --group-name tp7-alb-sg --description "ALB for TP7" --vpc-id $VPC_ID --query 'GroupId' --output text --region $AWS_REGION)
    aws ec2 authorize-security-group-ingress --group-id $ALB_SG --protocol tcp --port 80 --cidr 0.0.0.0/0 --region $AWS_REGION | Out-Null
    Write-Host "Created ALB Security Group: $ALB_SG"
} else {
    Write-Host "Using existing ALB Security Group: $ALB_SG"
}

# Create Security Group for ECS Tasks
$ECS_SG = (aws ec2 describe-security-groups --filters Name=group-name,Values=tp7-ecs-sg --query 'SecurityGroups[0].GroupId' --output text --region $AWS_REGION)
if ($ECS_SG -eq "None" -or -not $ECS_SG) {
    $ECS_SG = (aws ec2 create-security-group --group-name tp7-ecs-sg --description "ECS tasks for TP7" --vpc-id $VPC_ID --query 'GroupId' --output text --region $AWS_REGION)
    aws ec2 authorize-security-group-ingress --group-id $ECS_SG --protocol tcp --port 3000 --source-group $ALB_SG --region $AWS_REGION | Out-Null
    Write-Host "Created ECS Security Group: $ECS_SG"
} else {
    Write-Host "Using existing ECS Security Group: $ECS_SG"
}

# --- 6. Create ALB and Target Group ---
Write-Host "`n[6/7] Creating Load Balancer..." -ForegroundColor Yellow
$TG_ARN = (aws elbv2 describe-target-groups --names tp7-tg --query 'TargetGroups[0].TargetGroupArn' --output text --region $AWS_REGION 2>$null)
if ($TG_ARN -eq "None" -or -not $TG_ARN) {
    $TG_ARN = (aws elbv2 create-target-group `
        --name tp7-tg --protocol HTTP --port 3000 --vpc-id $VPC_ID `
        --target-type ip --health-check-path /health `
        --query 'TargetGroups[0].TargetGroupArn' --output text --region $AWS_REGION)
    Write-Host "Created Target Group: $TG_ARN"
} else {
    Write-Host "Using existing Target Group: $TG_ARN"
}

$ALB_ARN = (aws elbv2 describe-load-balancers --names tp7-alb --query 'LoadBalancers[0].LoadBalancerArn' --output text --region $AWS_REGION 2>$null)
if ($ALB_ARN -eq "None" -or -not $ALB_ARN) {
    $ALB_ARN = (aws elbv2 create-load-balancer --name tp7-alb `
        --subnets $SUBNET_LIST[0] $SUBNET_LIST[1] `
        --security-groups $ALB_SG --query 'LoadBalancers[0].LoadBalancerArn' --output text --region $AWS_REGION)
    Write-Host "Created ALB: $ALB_ARN"
} else {
    Write-Host "Using existing ALB: $ALB_ARN"
}

$LISTENER_ARN = (aws elbv2 describe-listeners --load-balancer-arn $ALB_ARN --query 'Listeners[0].ListenerArn' --output text --region $AWS_REGION 2>$null)
if ($LISTENER_ARN -eq "None" -or -not $LISTENER_ARN) {
    aws elbv2 create-listener --load-balancer-arn $ALB_ARN --protocol HTTP --port 80 `
        --default-actions Type=forward,TargetGroupArn=$TG_ARN --region $AWS_REGION | Out-Null
    Write-Host "Created HTTP Listener."
} else {
    Write-Host "Listener already exists."
}

# --- 7. Create ECS Service with Auto Scaling ---
Write-Host "`n[7/7] Creating ECS Service..." -ForegroundColor Yellow
$SVC_EXISTS = (aws ecs describe-services --cluster $PROJECT --services tp7-service --query 'services[0].status' --output text --region $AWS_REGION 2>$null)
if ($SVC_EXISTS -eq "ACTIVE") {
    Write-Host "Service already exists. Updating..."
    aws ecs update-service --cluster $PROJECT --service tp7-service --task-definition tp7-task --force-new-deployment --region $AWS_REGION | Out-Null
} else {
    aws ecs create-service --cluster $PROJECT --service-name tp7-service --task-definition tp7-task `
        --desired-count 2 --launch-type FARGATE `
        --network-configuration "awsvpcConfiguration={subnets=[$($SUBNET_LIST[0]),$($SUBNET_LIST[1])],securityGroups=[$ECS_SG],assignPublicIp=ENABLED}" `
        --load-balancers targetGroupArn=$TG_ARN,containerName=tp7-app,containerPort=3000 `
        --region $AWS_REGION | Out-Null
    Write-Host "Service created with 2 tasks."
}

# --- 8. Configure Auto Scaling ---
Write-Host "`n[*] Configuring Auto Scaling..." -ForegroundColor Yellow
$RESOURCE_ID = "service/$PROJECT/tp7-service"
aws application-autoscaling register-scalable-target `
    --service-namespace ecs --resource-id $RESOURCE_ID --scalable-dimension ecs:service:DesiredCount `
    --min-capacity 1 --max-capacity 4 --region $AWS_REGION 2>$null | Out-Null

aws application-autoscaling put-scaling-policy `
    --service-namespace ecs --resource-id $RESOURCE_ID --scalable-dimension ecs:service:DesiredCount `
    --policy-name tp7-scale-up --policy-type TargetTrackingScaling `
    --target-tracking-scaling-policy-configuration '{"PredefinedMetricSpecification":{"PredefinedMetricType":"ECSServiceAverageCPUUtilization"},"TargetValue":70.0,"ScaleOutCooldown":60,"ScaleInCooldown":60}' `
    --region $AWS_REGION 2>$null | Out-Null

Write-Host "Auto Scaling configured (1-4 tasks, target CPU 70%)."

# --- Summary ---
$ALB_DNS = (aws elbv2 describe-load-balancers --names tp7-alb --query 'LoadBalancers[0].DNSName' --output text --region $AWS_REGION)
Write-Host "`n=== Deployment Complete ===" -ForegroundColor Green
Write-Host "ALB DNS: http://$ALB_DNS"
Write-Host "Cluster: $PROJECT"
Write-Host "Service: tp7-service"
Write-Host "Task Def: tp7-task"
Write-Host "`nCheck service status:"
Write-Host "  aws ecs describe-services --cluster $PROJECT --services tp7-service --region $AWS_REGION"
