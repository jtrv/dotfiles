#!/bin/sh
# Bar: rustic 1.0 -> re-assess switching nixos-config's B2 backup from restic to rustic (module, test and notes: nixos-config's local branch `rustic`)
t=$(curl -sf https://api.github.com/repos/rustic-rs/rustic/releases/latest | grep -o '"tag_name": *"[^"]*"' | head -1 | cut -d'"' -f4)
case "$t" in
  "") echo "UNKNOWN: GitHub API unreachable or rate-limited" ;;
  v0.*) echo "NOT-READY: rustic latest is $t, pre-1.0" ;;
  v[1-9]*) echo "CHECK: rustic $t released - in nixos-config run git show rustic:docs/backup/rustic.md, then mise run test-rustic on that branch with the new version" ;;
  *) echo "UNKNOWN: unexpected rustic tag '$t'" ;;
esac
