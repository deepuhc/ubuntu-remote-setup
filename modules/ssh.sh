#!/bin/bash
set -euo pipefail

echo "=== SSH Server Setup ==="

if [ "$EUID" -ne 0 ]; then
    echo "Error: run with sudo"
    exit 1
fi

apt update -qq
apt install -y openssh-server

systemctl enable ssh
systemctl start ssh

sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
sed -i 's/^#\?PubkeyAuthentication.*/PubkeyAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config

systemctl restart ssh

LOCAL_IP=$(hostname -I | awk '{print $1}')
CURRENT_USER=${SUDO_USER:-$(logname)}

echo ""
echo "Done. SSH is running on port 22."
echo ""
echo "From your client machine, set up key-based login:"
echo "  ssh-copy-id ${CURRENT_USER}@${LOCAL_IP}"
echo ""
echo "Once that works, disable password auth for better security:"
echo "  sudo sed -i 's/^PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config"
echo "  sudo systemctl restart ssh"
