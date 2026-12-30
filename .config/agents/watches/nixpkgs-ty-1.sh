#!/bin/sh
# Bar: ty on nixos-unstable >= the uv tool install (>=1.0 when uv has none) -> flake update + switch, then `uv tool uninstall ty` (the uv install shadows the nixpkgs ty until then)
# The bar tracks the uv version: switching to an older nixpkgs ty would be a downgrade.
command -v gh >/dev/null || { echo "UNKNOWN: gh not installed"; exit 0; }
v=$(gh api 'repos/NixOS/nixpkgs/contents/pkgs/by-name/ty/ty/package.nix?ref=nixos-unstable' --jq .content 2>/dev/null | base64 -d | sed -n 's/^ *version = "\(.*\)";/\1/p' | head -1)
[ -z "$v" ] && { echo "UNKNOWN: could not read ty version on nixos-unstable (auth/network or file moved)"; exit 0; }
bar=$(uv tool list 2>/dev/null | sed -n 's/^ty v//p')
[ -n "$bar" ] || bar=1.0
if [ "$(printf '%s\n%s\n' "$bar" "$v" | sort -V | head -1)" = "$bar" ]; then
  echo "CHECK: ty $v on nixos-unstable (uv has ${bar}) — nix flake update + nh os switch, then uv tool uninstall ty"
else
  echo "NOT-READY: ty $v on nixos-unstable (bar: >=$bar, the uv install)"
fi
