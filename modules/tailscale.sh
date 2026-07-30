#!/bin/bash
set -euo pipefail

echo "=== Tailscale Setup ==="

if [ "$EUID" -ne 0 ]; then
    echo "Error: run with sudo"
    exit 1
fi

if command -v tailscale &> /dev/null; then
    echo "Tailscale is already installed."
else
    curl -fsSL https://tailscale.com/install.sh | sh
fi

systemctl enable tailscaled
systemctl start tailscaled

echo ""
echo "Logging in to Tailscale..."
echo "A browser window may open for authentication."
echo ""

tailscale up

TAILSCALE_IP=$(tailscale ip -4 2>/dev/null || echo "unknown")

echo ""
echo "Done. Tailscale is connected."
echo "  Tailscale IP: ${TAILSCALE_IP}"
echo ""
echo "Install Tailscale on your client machine too: https://tailscale.com/download"
echo "Then connect to this machine at: ${TAILSCALE_IP}"
