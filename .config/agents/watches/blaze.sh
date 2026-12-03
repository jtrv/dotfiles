#!/bin/sh
# Bar: Indexable's Blaze (indexable-inc/blaze, in-memory cargo rebuilds) packaged in nixpkgs, or a v1+ release -> trial it on zomerth/baijia-suo: incremental rebuild vs `mise run dev`, memory use, linking system libs inside `nix develop`. Deferred 2026-12-02: young (v0.<date> tags, own nightly toolchain), a few GB RAM, curl|sh install; baijia-suo rebuilds in ~1.5 s already.
# nixpkgs' `blaze` is the unrelated C++ blaze-lib, hence the code search on the owner.
command -v gh >/dev/null || { echo "UNKNOWN: gh not installed"; exit 0; }
tag=$(gh api repos/indexable-inc/blaze/releases/latest --jq .tag_name 2>/dev/null)
[ -z "$tag" ] && { echo "UNKNOWN: could not read the latest Blaze release (auth/network or repo moved)"; exit 0; }
hits=$(gh search code 'owner = "indexable-inc"' --repo NixOS/nixpkgs --json path --jq '.[].path' 2>/dev/null) || { echo "UNKNOWN: nixpkgs code search failed (latest Blaze $tag)"; exit 0; }
if [ -n "$hits" ]; then
  echo "CHECK: Blaze packaged in nixpkgs ($(echo "$hits" | head -1)); latest $tag"
  exit 0
fi
case "$tag" in
  v0.*) echo "NOT-READY: Blaze $tag, not in nixpkgs (bar: nixpkgs package or v1+)" ;;
  *) echo "CHECK: Blaze $tag released (bar: v1+) — trial it on the Rust projects" ;;
esac
