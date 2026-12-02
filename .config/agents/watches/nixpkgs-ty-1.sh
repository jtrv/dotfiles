#!/bin/sh
# Bar: ty >=1.0 on nixos-unstable (NixOS/nixpkgs#596203, via staging-nixos) -> flake update + switch, then `uv tool uninstall ty` (ty 1.0.0 is a uv tool install until then; it shadows the nixpkgs ty)
command -v gh >/dev/null || { echo "UNKNOWN: gh not installed"; exit 0; }
v=$(gh api 'repos/NixOS/nixpkgs/contents/pkgs/by-name/ty/ty/package.nix?ref=nixos-unstable' --jq .content 2>/dev/null | base64 -d | sed -n 's/^ *version = "\(.*\)";/\1/p' | head -1)
[ -z "$v" ] && { echo "UNKNOWN: could not read ty version on nixos-unstable (auth/network or file moved)"; exit 0; }
case "$v" in
  0.*) echo "NOT-READY: ty $v on nixos-unstable (bar: >=1.0)" ;;
  *) echo "CHECK: ty $v on nixos-unstable — nix flake update + nh os switch, then uv tool uninstall ty" ;;
esac
