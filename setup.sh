#!/bin/bash

# Specifeis the script should be run using the bash shell
# Stops the script immediately if any command fails to prevent broken configuration


set -e

echo "Starting sever provisioning..."

# ====================================
# PHASE 2: CORE PROVISIONING
# ====================================
echo "1. Updating system packages..."

# 'apt update' fetches the latest package lists from the repositories
# 'apt upgrade -y' installs the updates automatically without asking for confirmation
sleep 3
apt update&> /dev/null  && apt upgrade -y &> /dev/null

echo "2. Installing Nginx, Node.js, Python, and GIT...."

# 'apt install -y' installs the listed software packages automatically
sleep 3
apt install -y nginx nodejs python3 git &> /dev/null

# ===============================
# PHASE 3: SECURITY & FIREWALL
# ===============================

echo "3.Creating the sysadmin user..."
# Check  if  user already exists to ensure idempotency
if id "sysadmin" &>/dev/null; then
    echo "User sysadmin already exists, skipping creation."
else
   # Create 'sysadmin' user with a home directory (-m) and bash shell (-s)
    useradd -m -s /bin/bash sysadmin
fi
# Add 'sysadmin' to the sudo group for adminstrative privileges

usermod -aG sudo sysadmin

sleep 2

echo "4. Configuring the UFW Firewall..."
# Detect if the environment is WSL to prevent kernel errors
if grep -qE "(Microsoft|WSL)" /proc/version &> /dev/null; then
    echo "WSL environment detected. Skipping UFW configuration."
else
   # Allow SSH connections (Port 22)
   ufw allow OpenSSH
   # Allow HTTP/HTTPS web traffic (Ports 80 and 443)
   ufw allow 'Nginx Full'
   # Enable the firewall without prompting for confirmation
   ufw --force enable
fi

sleep 2

echo "5. Hardening SSH Security..."
# Find 'PermitRootLogin' in the SSH config and change it to 'no'
sed -i 's/^.*PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
# Restart the SSH daemon to apply the new configuration
systemctl restart sshd

# ==================================
# PHASE 4: HEALTH CHECK
# ==================================

sleep 3

echo "6. Running Health Checks..."
sleep 3 

# Define a custom function to verify if a service is actively running 
check_service() {
    # Check if the service passed as $1 is active; run silently
    if systemctl is-active --quiet $1; then
sleep 2
         echo "SUCCESS: $1 is Running!"
    else
sleep 2
        echo "ERROR: $1 Failed to start."
    fi
}
sleep 3
# Call the function to verify our essential services
check_service nginx
check_service ssh

echo "Server Setup is 100% complete!"
