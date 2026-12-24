# Sourced by release-bundle.sh and release-tag.sh: the version, and the checks both need.
cd "$(dirname "${BASH_SOURCE[0]}")/.."
die() { echo "error: $*" >&2; exit 1; }
code=$(sed -nE 's/^ *versionCode = ([0-9]+).*/\1/p' androidApp/build.gradle.kts)
version=$(sed -nE 's/^ *versionName = "([^"]+)".*/\1/p' androidApp/build.gradle.kts)
[ -n "$code" ] && [ -n "$version" ] || die "no versionCode or versionName in androidApp/build.gradle.kts"
tag=v$version
echo "Dialett da Rögn $version (versionCode $code), commit $(git rev-parse --short HEAD)"
[ -z "$(git status --porcelain)" ] || { git status --short; die "commit these changes first: a release is built from a commit"; }
for lang in en-US it-IT; do
    [ -s "fastlane/metadata/android/$lang/changelogs/$code.txt" ] || die "no fastlane/metadata/android/$lang/changelogs/$code.txt"
done
tagged=$(git rev-parse -q --verify "refs/tags/$tag^{commit}" || true)
[ -z "$tagged" ] || [ "$tagged" = "$(git rev-parse HEAD)" ] ||
    die "$tag is already on another commit ($tagged): raise versionCode and versionName, or check out $tag"
