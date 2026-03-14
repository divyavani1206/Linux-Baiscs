#!/bin/bash

# Automated Deployment Script Example
# This script demonstrates a basic automated deployment for a web application

# Configuration
APP_NAME="myapp"
REMOTE_HOST="staging.example.com"
REMOTE_USER="deploy"
REMOTE_PATH="/var/www/$APP_NAME"
LOCAL_BUILD_DIR="./dist"

# Step 1: Build the application (if needed)
echo "Building application..."
npm run build  # Assuming Node.js app; adjust for your tech stack

# Step 2: Create backup of current deployment
echo "Creating backup on remote server..."
ssh $REMOTE_USER@$REMOTE_HOST "cp -r $REMOTE_PATH $REMOTE_PATH.backup.$(date +%Y%m%d_%H%M%S)"

# Step 3: Transfer new build to remote server
echo "Transferring files to remote server..."
rsync -avz --delete $LOCAL_BUILD_DIR/ $REMOTE_USER@$REMOTE_HOST:$REMOTE_PATH/

# Step 4: Restart services
echo "Restarting application service..."
ssh $REMOTE_USER@$REMOTE_HOST "sudo systemctl restart $APP_NAME"

# Step 5: Health check
echo "Performing health check..."
sleep 5
if curl -f http://$REMOTE_HOST/health > /dev/null 2>&1; then
    echo "Deployment successful!"
else
    echo "Deployment failed - health check unsuccessful"
    exit 1
fi

echo "Deployment completed."