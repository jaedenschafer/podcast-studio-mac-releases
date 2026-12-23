#!/bin/bash
# Is this the app as signed, does Gatekeeper let it in as a fresh download, and does it start?
set -euo pipefail
app=$1
codesign --verify --deep --strict --verbose=1 "$app"
codesign -dv "$app" 2>&1 | grep -E "^(Identifier|TeamIdentifier|Timestamp)|flags"
codesign -dv "$app" 2>&1 | grep -q "TeamIdentifier=8RK5YTXL77"
codesign -dv "$app/Contents/Resources/native/podcast-studio-screen" 2>&1 | grep -E "TeamIdentifier|flags"
xcrun stapler validate "$app"
xattr -r -w com.apple.quarantine "0081;00000000;Safari;" "$app"
spctl --assess --type execute --verbose=2 "$app"
xattr -r -d com.apple.quarantine "$app"
[ "${2:-}" = only-look ] && exit 0
"$app/Contents/MacOS/Podcast Studio" > /tmp/run.log 2>&1 & pid=$!
sleep 20
if ! kill -0 $pid 2>/dev/null; then echo "It closed by itself:"; tail -30 /tmp/run.log; exit 1; fi
echo "running, with $(pgrep -f "$(basename "$app")/Contents/Frameworks" | wc -l | tr -d ' ') helpers"
pgrep -f "Helper \(Renderer\)" > /dev/null
screencapture -x /tmp/screen.png || true
kill $pid; sleep 3
