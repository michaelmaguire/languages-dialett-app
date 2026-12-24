#!/bin/bash
# Test, build and check the signed App Bundle for Google Play, in the android-dev container
# (ansible-config, doc/android-dev.md). Changes nothing outside the git-ignored build folders.
set -euo pipefail
. "$(dirname "$0")/release-common.sh"
# The upload key Play accepts (RSA, since 2026-11-22), by the start and end of its certificate's fingerprint
key_start=36:24:F1:2B key_end=9C:87:86
out=androidApp/build/outputs/bundle/release/androidApp-release.aab
android-dev bash -c 'cd "$1" && ./gradlew --no-daemon --console=plain :shared:testAndroidHostTest :androidApp:bundleRelease' _ "$PWD"
cert=$(android-dev keytool -printcert -jarfile "$PWD/$out")
grep -qE "SHA(1|256): $key_start:.*:$key_end\s*$" <<<"$cert" ||
    { grep -E 'SHA|Algorithm|Not a signed' <<<"$cert" || true; die "$out is not signed with the Play upload key"; }
named=androidApp/build/outputs/bundle/release/dialett-da-rogn-$version-$code.aab
cp "$out" "$named"
echo "Signed with the Play upload key. Upload this file:"
echo "$PWD/$named"
