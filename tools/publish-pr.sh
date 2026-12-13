#!/usr/bin/env bash
# Builds a pull request of unspot-x/user-app-flutter into the folder pr-<N>/ of
# this repository (served at /user-app-flutter-hosting/pr-<N>/). The root
# publication (main) is not touched.
#
#   tools/publish-pr.sh <N> <path to a user-app-flutter checkout at the PR head>
#
# The deployment config is copied from the root publication. The script does
# not commit or push.
set -euo pipefail

N=${1:?usage: tools/publish-pr.sh <PR number> <checkout>}
SRC=${2:?usage: tools/publish-pr.sh <PR number> <checkout>}
[[ "$N" =~ ^[0-9]+$ ]] || { echo "error: PR number must be digits" >&2; exit 1; }
HOSTING=$(cd "$(dirname "$0")/.." && pwd)
SRC=$(cd "$SRC" && pwd)
OUT="$HOSTING/pr-$N"

if [ -n "$(git -C "$SRC" status --porcelain)" ]; then
  echo "error: $SRC has uncommitted changes" >&2
  exit 1
fi
SHA=$(git -C "$SRC" rev-parse HEAD)

(cd "$SRC" && flutter pub get >/dev/null && flutter build web --release \
  --base-href "/user-app-flutter-hosting/pr-$N/" --dart-define=ENV=preview)

rm -rf "$OUT"
cp -R "$SRC/build/web" "$OUT"
# The engine loads CanvasKit from the gstatic CDN (default web resources CDN),
# so the local copy (about 37 MB) is not needed in a preview.
rm -rf "$OUT/canvaskit"
rm -f "$OUT/.last_build_id"
if [ -f "$HOSTING/assets/assets/config/config.json" ]; then
  cp "$HOSTING/assets/assets/config/config.json" "$OUT/assets/assets/config/config.json"
fi
printf 'PR #%s\nSHA %s\nBuilt %s\n' "$N" "$SHA" "$(date -u +%Y-%m-%dT%H:%MZ)" > "$OUT/PREVIEW.txt"

echo "Built PR #$N ($SHA) into $OUT. Commit:"
echo "  git -C $HOSTING add -A pr-$N && git -C $HOSTING commit -m \"chore: preview PR #$N ${SHA:0:7}\""
