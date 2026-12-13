#!/usr/bin/env bash
# Removes pr-<N>/ folders whose pull request in unspot-x/user-app-flutter is
# closed or merged. Needs the gh CLI. Does not commit or push.
set -euo pipefail
HOSTING=$(cd "$(dirname "$0")/.." && pwd)
for dir in "$HOSTING"/pr-*/; do
  [ -d "$dir" ] || continue
  n=$(basename "$dir"); n=${n#pr-}
  state=$(gh api "repos/unspot-x/user-app-flutter/pulls/$n" --jq .state 2>/dev/null || echo unknown)
  if [ "$state" = closed ]; then
    rm -rf "$dir"
    echo "removed pr-$n (closed)"
  else
    echo "kept pr-$n ($state)"
  fi
done
