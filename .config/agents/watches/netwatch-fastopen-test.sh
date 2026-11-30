#!/bin/sh
# Bar: nixos-config's locked nixpkgs ships netwatch newer than 0.39.0 -> delete
# the netwatch override in nixos-config/nixos/pkgs/default.nix.
# Upstream fixed the test in v1.0.0 (renamed to
# parser_layer_leaves_autobind_open_and_fast_open_to_the_kernel, accepts EACCES);
# the override is gated on 0.39.0, so it already stops applying after a bump.
command -v gh >/dev/null || { echo "UNKNOWN: gh not installed"; exit 0; }
lock="$HOME/repos/nixos-config/flake.lock"
rev=$(jq -r '.nodes[.nodes.root.inputs.nixpkgs].locked.rev // empty' "$lock" 2>/dev/null)
[ -n "$rev" ] || { echo "UNKNOWN: no nixpkgs rev in $lock"; exit 0; }
ver() {
  gh api "repos/NixOS/nixpkgs/contents/pkgs/by-name/ne/netwatch/package.nix?ref=$1" --jq .content 2>/dev/null |
    base64 -d | sed -n 's/^ *version = "\(.*\)";/\1/p' | head -1
}
locked=$(ver "$rev")
[ -n "$locked" ] || { echo "UNKNOWN: could not read netwatch version at nixpkgs $rev"; exit 0; }
if [ "$locked" != 0.39.0 ]; then
  echo "CHECK: locked nixpkgs has netwatch $locked - delete the netwatch override in nixos/pkgs/default.nix"
else
  echo "NOT-READY: locked nixpkgs still has netwatch 0.39.0 (nixos-unstable: $(ver nixos-unstable)) - flake update drops the skip"
fi
