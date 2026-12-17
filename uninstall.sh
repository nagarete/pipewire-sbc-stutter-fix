#!/usr/bin/env bash
# Removes the patched codec and goes back to the stock one.
set -euo pipefail
unit=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/wireplumber.service.d
rm -f "$unit/sbc-stutter-fix.conf"
rmdir "$unit" 2>/dev/null || true
rm -rf "$HOME/.local/lib/pipewire-sbc-stutter-fix"
systemctl --user daemon-reload
systemctl --user restart wireplumber
echo "removed. WirePlumber uses the stock codec again."
