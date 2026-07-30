#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "========================================"
echo "  Ubuntu Remote Access Setup"
echo "========================================"
echo ""
echo "This will configure your machine for remote access:"
echo "  1. SSH server (key-based auth)"
echo "  2. RDP (GNOME Remote Desktop)"
echo "  3. Tailscale (access from anywhere)"
echo "  4. Always-on (auto-login, no sleep)"
echo ""

if ! pgrep -x "gnome-shell" > /dev/null; then
    echo "WARNING: GNOME desktop session not detected."
    echo "The RDP module requires a local GNOME session."
    echo "If you're running this over SSH, the RDP step will be skipped."
    echo ""
fi

read -rp "Continue? [Y/n] " CONFIRM
CONFIRM=${CONFIRM:-Y}
if [[ ! "$CONFIRM" =~ ^[Yy] ]]; then
    echo "Aborted."
    exit 0
fi

echo ""
echo "--- Step 1/4: SSH ---"
sudo "$SCRIPT_DIR/modules/ssh.sh"

echo ""
echo "--- Step 2/4: RDP ---"
if pgrep -x "gnome-shell" > /dev/null; then
    "$SCRIPT_DIR/modules/rdp.sh"
else
    echo "Skipped (no GNOME session). Run './modules/rdp.sh' from a local terminal later."
fi

echo ""
echo "--- Step 3/4: Tailscale ---"
sudo "$SCRIPT_DIR/modules/tailscale.sh"

echo ""
echo "--- Step 4/4: Always-on ---"
sudo "$SCRIPT_DIR/modules/no-sleep.sh"

echo ""
echo "========================================"
echo "  Setup complete!"
echo "========================================"
echo ""
echo "Connect to this machine with:"
LOCAL_IP=$(hostname -I | awk '{print $1}')
TS_IP=$(tailscale ip -4 2>/dev/null || echo "<tailscale-ip>")
echo "  Same network:  ${LOCAL_IP}"
echo "  From anywhere: ${TS_IP}"
echo ""
echo "RDP client: use port 3389 with the credentials you set."
echo "SSH: ssh $(whoami)@${TS_IP}"
