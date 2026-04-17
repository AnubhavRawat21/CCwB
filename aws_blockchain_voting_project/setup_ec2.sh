#!/bin/bash

# AWS EC2 Setup Script for Blockchain Voting Project
# This script installs dependencies and configures Nginx/Flask.

echo "🚀 Starting EC2 Setup..."

# 1. Update and Install System Dependencies
echo "📦 Updating system packages..."
sudo apt update -y
sudo apt install -y python3-pip nginx git

# 2. Setup Project Directory (Assuming files are in /home/ubuntu/project)
PROJECT_DIR="/home/ubuntu/project"
if [ ! -d "$PROJECT_DIR" ]; then
    echo "❌ Project directory $PROJECT_DIR not found. Please upload your files first."
    exit 1
fi

# 3. Install Python Dependencies
echo "🐍 Installing Python dependencies..."
pip3 install -r "$PROJECT_DIR/backend/requirements.txt"

# 4. Configure Nginx for Frontend
echo "🌐 Configuring Nginx..."
# Copy index.html to the default Nginx web root
sudo cp "$PROJECT_DIR/frontend/index.html" /var/www/html/index.html

# Restart Nginx to apply changes
sudo systemctl restart nginx
sudo systemctl enable nginx

# 5. Setup Flask Backend as a Systemd Service (Optional but Recommended)
# This keeps the backend running even if you disconnect from SSH.
echo "⚙️ Setting up Flask service..."
cat <<EOF | sudo tee /etc/systemd/system/voting-backend.service
[Unit]
Description=Flask Backend for Blockchain Voting
After=network.target

[Service]
User=ubuntu
WorkingDirectory=$PROJECT_DIR/backend
ExecStart=/usr/bin/python3 app.py
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# Start and Enable the service
sudo systemctl daemon-reload
sudo systemctl start voting-backend
sudo systemctl enable voting-backend

echo "✅ Setup Complete!"
echo "------------------------------------------------"
echo "Frontend: http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)/"
echo "Backend API: http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4):5000/chain"
echo "------------------------------------------------"
echo "Note: Ensure Security Group allows ports 80 (HTTP) and 5000 (Custom TCP)."
