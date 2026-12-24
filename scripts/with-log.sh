#!/bin/bash
# Run a command with its output on the terminal and in logs/<name>-YYYYmmdd-HHMMSS.log (git-ignored):
#   scripts/with-log.sh NAME COMMAND [ARG...]
set -uo pipefail
cd "$(dirname "$0")/.."
name=$1; shift
mkdir -p logs
log="$PWD/logs/$name-$(date +%Y%m%d-%H%M%S).log"
echo "log: $log"
"$@" 2>&1 | tee "$log"
status=${PIPESTATUS[0]}
[ "$status" = 0 ] || echo "$name failed (exit $status): see $log"
exit "$status"
