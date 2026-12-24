#!/bin/bash
# Tag the current commit v<versionName> and push main and the tag to GitHub, where F-Droid looks for new versions.
set -euo pipefail
. "$(dirname "$0")/release-common.sh"
[ "$(git branch --show-current)" = main ] || die "not on main"
[ -n "$tagged" ] || git tag "$tag"
git push origin main "$tag"
echo "$tag is on GitHub"
