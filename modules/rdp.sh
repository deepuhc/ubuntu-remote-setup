#!/bin/bash
set -euo pipefail

echo "=== GNOME Remote Desktop (RDP) Setup ==="

if [ "$EUID" -eq 0 ]; then
    echo "Error: do NOT run this script with sudo."
    echo "Run as your normal user: ./modules/rdp.sh"
    exit 1
fi

if ! pgrep -x "gnome-shell" > /dev/null; then
    echo "Error: GNOME desktop session not detected."
    echo "This script must be run from a local terminal (not over SSH)."
    echo ""
    echo "If you're on the machine physically, open a terminal and try again."
    exit 1
fi

read -rp "RDP username [$(whoami)]: " RDP_USER
RDP_USER=${RDP_USER:-$(whoami)}

read -rsp "RDP password: " RDP_PASS
echo ""
if [ -z "$RDP_PASS" ]; then
    echo "Error: password cannot be empty"
    exit 1
fi

grdctl rdp enable
grdctl rdp set-credentials "$RDP_USER" "$RDP_PASS"

systemctl --user daemon-reload 2>/dev/null || true
systemctl --user enable gnome-remote-desktop
systemctl --user restart gnome-remote-desktop

sleep 2

if ss -tlnp | grep -q ":3389"; then
    echo ""
    echo "Done. RDP is listening on port 3389."
    echo ""
    echo "Connect with any RDP client using:"
    echo "  IP:       $(hostname -I | awk '{print $1}')"
    echo "  Username: ${RDP_USER}"
    echo "  Password: (what you just set)"
else
    echo ""
    echo "Warning: port 3389 is not listening."
    echo "Check status with: systemctl --user status gnome-remote-desktop"
fi
