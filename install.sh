#!/usr/bin/env bash
# Installs the patched codec for the current user. Run it again after a PipeWire update.
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
dir=$HOME/.local/lib/pipewire-sbc-stutter-fix
unit=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/wireplumber.service.d

[[ $EUID -ne 0 ]] || { echo "run this as your normal user, not root" >&2; exit 1; }
systemctl --user daemon-reload
systemctl --user cat wireplumber.service >/dev/null 2>&1 || {
  echo "this needs WirePlumber running as a systemd user service" >&2; exit 1; }

"$here/build.sh" "$dir"
pkg-config --variable=plugindir libspa-0.2 > "$dir/plugin-dir"
install -m755 "$here/run-wireplumber" "$dir/run-wireplumber"
mkdir -p "$unit"
cat > "$unit/sbc-stutter-fix.conf" <<UNIT
[Service]
ExecStart=
ExecStart="$dir/run-wireplumber"
UNIT
systemctl --user daemon-reload
systemctl --user restart wireplumber
echo "installed. If your speaker does not come back by itself, reconnect it."
