#!/bin/bash

# Automated Ubuntu Server Provisioning & Security Hardening Script
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Error: Please run this script as root (e.g., sudo ./setup.sh)." >&2
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive

echo "Starting server provisioning..."

# ====================================
# PHASE 1: CORE PROVISIONING
# ====================================
echo "1. Updating system packages..."
apt-get update
apt-get upgrade -y

echo "2. Installing Nginx, Node.js, Python3, and Git..."
apt-get install -y nginx nodejs python3 git

# ====================================
# PHASE 2: USER & FIREWALL SETUP
# ====================================
echo "3. Creating sysadmin user..."
if id "sysadmin" &>/dev/null; then
  echo "User sysadmin already exists, skipping creation."
else
  useradd -m -s /bin/bash sysadmin
fi
usermod -aG sudo sysadmin

echo "4. Configuring UFW firewall..."
if grep -qiE "(Microsoft|WSL)" /proc/version 2>/dev/null; then
  echo "WSL environment detected. Skipping UFW configuration."
elif command -v ufw &>/dev/null; then
  ufw allow OpenSSH
  ufw allow 'Nginx Full'
  ufw --force enable
else
  echo "Warning: ufw not found, skipping firewall setup." >&2
fi

# ====================================
# PHASE 3: SSH HARDENING
# ====================================
echo "5. Hardening SSH security..."
mkdir -p /etc/ssh/sshd_config.d
cat <<'EOF' > /etc/ssh/sshd_config.d/99-hardening.conf
PermitRootLogin no
EOF

sshd -t

SSH_SERVICE="ssh"
if ! systemctl list-unit-files ssh.service --no-legend 2>/dev/null | grep -q "ssh.service"; then
  SSH_SERVICE="sshd"
fi
systemctl restart "${SSH_SERVICE}"

# ====================================
# PHASE 4: HEALTH CHECKS
# ====================================
echo "6. Running health checks..."

check_service() {
  local service_name="$1"
  if systemctl is-active --quiet "${service_name}"; then
    echo "SUCCESS: ${service_name} is running."
  else
    echo "ERROR: ${service_name} failed to start." >&2
    return 1
  fi
}

check_service nginx
check_service "${SSH_SERVICE}"

echo "Server setup is complete!"
