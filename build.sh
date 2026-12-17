#!/usr/bin/env bash
# build.sh OUTDIR [compiler flags]
# Downloads the SBC codec source for the installed PipeWire version, patches it and builds it.
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
[[ $# -ge 1 ]] || { echo "usage: build.sh OUTDIR [compiler flags]" >&2; exit 2; }
out=$1; shift

for tool in curl patch gcc pkg-config pipewire; do
  command -v "$tool" >/dev/null || { echo "missing: $tool" >&2; exit 1; }
done
pkg-config --exists sbc libspa-0.2 bluez || {
  echo "missing development files for sbc, PipeWire (libspa-0.2) or BlueZ" >&2; exit 1; }

version=$(pipewire --version | sed -n 's/^Linked with libpipewire //p')
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "cannot read the PipeWire version: '$version'" >&2; exit 1; }

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
base=https://gitlab.freedesktop.org/pipewire/pipewire/-/raw/$version/spa/plugins/bluez5
for f in a2dp-codec-sbc.c media-codecs.c media-codecs.h rtp.h a2dp-codec-caps.h bap-codec-caps.h; do
  curl -fsSL --retry 2 "$base/$f" -o "$tmp/$f" || { echo "could not download $f for PipeWire $version" >&2; exit 1; }
done
patch --fuzz=0 -s -d "$tmp" -p1 < "$here/sbc-2dh5.patch" || {
  echo "the patch does not fit PipeWire $version" >&2; exit 1; }

mkdir -p "$out/bluez5"
read -ra flags <<< "$(pkg-config --cflags --libs sbc libspa-0.2 bluez)"
gcc -O2 -shared -fPIC -Wall -DCODEC_PLUGIN -I"$tmp" "$@" \
  "$tmp/a2dp-codec-sbc.c" "$tmp/media-codecs.c" "${flags[@]}" \
  -o "$tmp/codec.so"
install -m755 "$tmp/codec.so" "$out/bluez5/libspa-codec-bluez5-sbc.so"
echo "$version" > "$out/built-for"
echo "built the patched SBC codec for PipeWire $version"
