#!/bin/bash
# Build the optimised "preview" app and install it on the phone connected with adb (or PHONE=ip:port),
# beside the one from Google Play. Running it again updates it.
set -euo pipefail
cd "$(dirname "$0")/.."
app=ca.michaelmaguire.languages.dialett.rogn.preview
# over Wi-Fi one phone can be listed twice (address and mDNS name): count phones by serial number
phone=${PHONE:-}
if [ -z "$phone" ]; then
    declare -A found=()
    for d in $(android-dev adb devices </dev/null | awk '$2 == "device" {print $1}' | sort -r); do
        found[$(android-dev adb -s "$d" shell getprop ro.serialno </dev/null | tr -d '\r')]=$d
    done
    [ "${#found[@]}" = 1 ] || { echo "error: ${#found[@]} phones connected; connect one, or give PHONE=ip:port" >&2; exit 1; }
    phone=${found[*]}
fi
echo "phone: $phone"
# Wi-Fi debugging can drop while the phone sleeps: every step on the phone gives up instead of hanging
on_phone() {
    timeout "$1" android-dev adb -s "$phone" "${@:2}" </dev/null ||
        { echo "error: the phone isn't answering: unlock it, keep its screen on, reconnect adb and run this again" >&2; exit 1; }
}
on_phone 10 shell true
android-dev bash -c 'cd "$1" && ./gradlew --no-daemon --console=plain :androidApp:assemblePreview' _ "$PWD"
on_phone 60 install -r "$PWD/androidApp/build/outputs/apk/preview/androidApp-preview.apk"
# compile it to native code now, as Google Play's installs are
on_phone 60 shell cmd package compile -m speed -f "$app"
on_phone 10 shell dumpsys package "$app" | grep -E 'versionCode|versionName'
echo "Installed \"Dialett preview\""
