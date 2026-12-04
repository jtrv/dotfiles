#!/bin/sh
# Bar: rustic 1.0 -> re-assess switching nixos-config's B2 backup from restic to rustic (docs/backup/rustic.md in nixos-config)
t=$(curl -sf https://api.github.com/repos/rustic-rs/rustic/releases/latest | grep -o '"tag_name": *"[^"]*"' | head -1 | cut -d'"' -f4)
case "$t" in
  "") echo "UNKNOWN: GitHub API unreachable or rate-limited" ;;
  v0.*) echo "NOT-READY: rustic latest is $t, pre-1.0" ;;
  v[1-9]*) echo "CHECK: rustic $t released - re-read docs/backup/rustic.md in nixos-config, re-run its VM test on the new version" ;;
  *) echo "UNKNOWN: unexpected rustic tag '$t'" ;;
esac
