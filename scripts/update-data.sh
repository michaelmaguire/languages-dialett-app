#!/bin/sh
# Refresh the app's data from the languages-dialett repository checked out beside this one
# (or DATA_REPO=path): runs its step 6 into shared/.../files/dialett.json. Run its full build first
# (pipeline/build_all.sh) if its content changed. If only the edition (the time it was made) would
# change, the file is left as it is.
set -e
here=$(cd "$(dirname "$0")/.." && pwd)
data=${DATA_REPO:-$here/../languages-dialett}
target=$here/shared/src/commonMain/composeResources/files/dialett.json
new=$(mktemp)
trap 'rm -f "$new"' EXIT
echo "languages-dialett: $(git -C "$data" log -1 --format='%h %ad %s' --date=short)"
[ -z "$(git -C "$data" status --porcelain)" ] || echo "warning: languages-dialett has uncommitted changes"
"$data/pipeline/.venv/bin/python" "$data/pipeline/step6_build_app_data.py" --out "$new"
if "$data/pipeline/.venv/bin/python" - "$target" "$new" <<'PY'
import json, sys
old, new = (json.load(open(p, encoding="utf-8")) for p in sys.argv[1:])
old.pop("edition"), new.pop("edition")
sys.exit(0 if old == new else 1)
PY
then
    echo "No change in content: $target left as it is"
else
    cat "$new" > "$target"
    echo "Updated $target"
fi
