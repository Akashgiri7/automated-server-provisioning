# Automated Server Provisioning

A Bash script to automate initial provisioning, firewall setup, and SSH security hardening for a fresh Ubuntu server.

## Features

- **Non-interactive Package Provisioning:** Updates system packages and installs `nginx`, `nodejs`, `python3`, and `git` with `DEBIAN_FRONTEND=noninteractive`.
- **Idempotent Admin User Setup:** Creates a `sysadmin` user with `sudo` privileges if it does not already exist.
- **UFW Firewall Configuration:** Allows `OpenSSH` and `Nginx Full` traffic and enables UFW (automatically skipped in WSL environments).
- **SSH Hardening with Validation:** Writes `/etc/ssh/sshd_config.d/99-hardening.conf` (`PermitRootLogin no`), validates syntax via `sshd -t` before restarting, and handles `ssh`/`sshd` unit detection.
- **Service Health Checks:** Verifies `nginx` and `ssh` are active via `systemctl is-active`.

## Usage

1. Spin up a fresh Ubuntu server (e.g., AWS EC2 or local VM).
2. Clone this repository or download `setup.sh`.
3. Make the script executable and run it as root:

```bash
chmod +x setup.sh
sudo ./setup.sh
```

## Linting

This repository uses **ShellCheck** in GitHub Actions (`.github/workflows/lint.yml`) to validate `setup.sh` on every push and pull request.
