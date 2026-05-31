# 🖥️ Automated Server Provisioning Script

    ## 📖 Overview
    This Bash script automates the setup and security hardening of a
  fresh Ubuntu Linux server. It is designed to save time and prevent
  human error when deploying new web servers.

    ## ✨ Features
    - **Core Software:** Automatically installs Nginx, Node.js, Python3,
  and Git.
    - **Security Hardening:** Disables root SSH login to protect against
  brute-force attacks.
    - **Firewall Setup:** Configures UFW to block all ports except
  OpenSSH and HTTP/HTTPS.
    - **Self-Testing:** Includes an automated health-check function to
  verify services are running.
    - **Idempotency:** Safely skips user creation and configurations if
  they already exist.

    ## 🚀 How to Use
    1. Spin up a fresh Ubuntu server (e.g., AWS EC2 or VirtualBox).
    2. Download the script to your server.
    3. Make it executable: `chmod +x setup.sh`
    4. Run the script as root: `sudo ./setup.sh`
