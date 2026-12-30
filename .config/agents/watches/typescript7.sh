#!/bin/sh
# Bar: Angular's compiler accepts TypeScript 7 and @vue/content-mapper has a stable release -> drop the TS6 side-by-side exception (contexts/typescript.md §1)
ng=$(curl -sf https://registry.npmjs.org/@angular/compiler-cli/latest | jq -r '.peerDependencies.typescript // empty')
vue=$(curl -sf https://registry.npmjs.org/@vue/content-mapper/latest | jq -r '.version // empty')
[ -n "$ng" ] && [ -n "$vue" ] || { echo "UNKNOWN: npm registry unreachable or package metadata changed"; exit 0; }
case $ng in *"<6"*) ng_ok= ;; *7*) ng_ok=1 ;; *) ng_ok= ;; esac
case $vue in *-*) vue_ok= ;; *) vue_ok=1 ;; esac
if [ -n "$ng_ok" ] && [ -n "$vue_ok" ]; then
  echo "CHECK: Angular takes typescript $ng, @vue/content-mapper $vue is stable — drop the TS6 side-by-side exception"
else
  echo "NOT-READY: Angular needs typescript $ng, @vue/content-mapper latest is $vue"
fi
