#!/bin/bash
# Wait for system updates to complete
sleep 10
# Kill any running yum processes
sudo pkill -9 yum || true
# Wait until the yum lock is released
while sudo fuser /var/run/yum.pid >/dev/null 2>&1; do 
    echo "Waiting for yum lock..."; 
    sleep 5; 
done
# Remove yum lock files
sudo rm -rf /var/run/yum.pid
# Stop and disable automatic yum updates
sudo systemctl stop yum-cron || true
sudo systemctl disable yum-cron || true
# Clean and update yum repositories
sudo yum clean all
sudo yum update -y
# Install Apache web server
sudo yum install -y httpd
# Enable and start Apache
sudo systemctl enable httpd
sudo systemctl start httpd
# Create a basic HTML page
echo "<html><body><h1>Welcome to T2S Web Server</h1></body></html>" | sudo tee /var/www/html/index.html
