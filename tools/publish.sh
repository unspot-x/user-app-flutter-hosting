#!/usr/bin/env bash
# Builds the Flutter web app from a checkout of unspot-x/user-app-flutter and
# replaces the published files of this repository with the result.
#
#   tools/publish.sh <path to user-app-flutter checkout> [base href]
#
# The checkout must be at the commit to publish (clean tree). Base href
# defaults to /user-app-flutter-hosting/ (GitHub Pages project site); use /
# for a custom domain. The script does not commit or push.
set -euo pipefail

SRC=${1:?usage: tools/publish.sh <user-app-flutter checkout> [base href]}
BASE_HREF=${2:-/user-app-flutter-hosting/}
HOSTING=$(cd "$(dirname "$0")/.." && pwd)
SRC=$(cd "$SRC" && pwd)

if [ -n "$(git -C "$SRC" status --porcelain)" ]; then
  echo "error: $SRC has uncommitted changes" >&2
  exit 1
fi
SHA=$(git -C "$SRC" rev-parse HEAD)
BRANCH=$(git -C "$SRC" rev-parse --abbrev-ref HEAD)

# Keep the deployment config across publications (it is edited here, not in
# the source repository).
CONFIG="$HOSTING/assets/assets/config/config.json"
SAVED_CONFIG=""
if [ -f "$CONFIG" ]; then
  SAVED_CONFIG=$(mktemp)
  cp "$CONFIG" "$SAVED_CONFIG"
fi

(cd "$SRC" && flutter pub get >/dev/null && flutter build web --release \
  --base-href "$BASE_HREF" --dart-define=ENV=preview)

# Replace everything except git data, the docs, this script and 404.html.
find "$HOSTING" -mindepth 1 -maxdepth 1 \
  ! -name .git ! -name README.md ! -name tools ! -name .nojekyll ! -name 404.html ! -name 'pr-*' \
  -exec rm -rf {} +
cp -R "$SRC/build/web/." "$HOSTING/"
# Debug symbols are not needed to run the app (about 1 MB each).
find "$HOSTING/canvaskit" -name '*.symbols' -delete
rm -f "$HOSTING/.last_build_id"
touch "$HOSTING/.nojekyll"
if [ -n "$SAVED_CONFIG" ]; then
  cp "$SAVED_CONFIG" "$CONFIG"
  rm -f "$SAVED_CONFIG"
fi

# Update the publication block of the README.
python3 - "$HOSTING/README.md" "$SHA" "$BRANCH" <<'PY'
import re, sys, datetime
path, sha, branch = sys.argv[1:]
text = open(path, encoding="utf-8").read()
block = (
    "<!-- unspot-publication:start -->\n"
    f"Источник: `unspot-x/user-app-flutter`, ветка `{branch}`, SHA `{sha}`.\n"
    f"Собрано: {datetime.date.today().isoformat()}.\n"
    "<!-- unspot-publication:end -->"
)
text = re.sub(r"<!-- unspot-publication:start -->.*?<!-- unspot-publication:end -->",
              block, text, flags=re.S)
open(path, "w", encoding="utf-8").write(text)
PY

echo "Built $SHA ($BRANCH) into $HOSTING. Review, then commit:"
echo "  git -C $HOSTING add -A && git -C $HOSTING commit -m \"chore: publish $BRANCH ${SHA:0:7}\""
