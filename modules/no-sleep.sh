#!/bin/bash
set -euo pipefail

echo "=== Always-On Setup (auto-login, no sleep) ==="

if [ "$EUID" -ne 0 ]; then
    echo "Error: run with sudo"
    exit 1
fi

CURRENT_USER=${SUDO_USER:-$(logname)}

# Disable sleep/suspend/hibernate
systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target

# Enable auto-login
if [ -f /etc/gdm3/custom.conf ]; then
    cat > /etc/gdm3/custom.conf << EOF
[daemon]
AutomaticLoginEnable=true
AutomaticLogin=${CURRENT_USER}

[security]

[xdmcp]

[chooser]

[debug]
EOF
    echo "Auto-login enabled for ${CURRENT_USER}."
else
    echo "Warning: /etc/gdm3/custom.conf not found. Auto-login not configured."
    echo "You may need to enable auto-login manually in Settings > Users."
fi

# Disable screen lock and idle blank (run as the target user)
sudo -u "$CURRENT_USER" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u "$CURRENT_USER")/bus" \
    gsettings set org.gnome.desktop.screensaver lock-enabled false 2>/dev/null || true
sudo -u "$CURRENT_USER" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u "$CURRENT_USER")/bus" \
    gsettings set org.gnome.desktop.session idle-delay 0 2>/dev/null || true
sudo -u "$CURRENT_USER" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u "$CURRENT_USER")/bus" \
    gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type 'nothing' 2>/dev/null || true

echo ""
echo "Done. This machine will:"
echo "  - Auto-login as ${CURRENT_USER} on boot"
echo "  - Never sleep, suspend, or hibernate"
echo "  - Never lock the screen or blank the display"
