#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
udid="$(xcrun simctl list devices available -j | python3 -c '
import json, sys
devices = json.load(sys.stdin)["devices"]
matches = [d for r, ds in devices.items() if ".iOS-" in r for d in ds
           if d["name"].startswith("iPhone") and d["state"] == "Shutdown"]
if not matches:
    sys.exit("No available iPhone simulator")
print(next((d for d in matches if d["name"] == "iPhone 17"), matches[0])["udid"])
')"
out="$(mktemp -d "${RUNNER_TEMP:-/tmp}/pocket-sim.XXXXXXXX")"
xcodebuild -project SwiftUIPocket.xcodeproj -scheme SwiftUIPocket \
  -configuration Debug -destination "platform=iOS Simulator,id=$udid" \
  -derivedDataPath "$out" build
xcrun simctl boot "$udid"
trap 'xcrun simctl shutdown "$udid" || true' EXIT
xcrun simctl bootstatus "$udid" -b
xcrun simctl install "$udid" "$out/Build/Products/Debug-iphonesimulator/SwiftUIPocket.app"
launch="$(xcrun simctl launch "$udid" dev.swiftuipocket.tinywins)"
echo "$launch"
sleep 4
pid="${launch##* }"
[[ "$pid" =~ ^[0-9]+$ ]]
kill -0 "$pid"
echo 'Simulator launch passed (process alive after 4 seconds).' | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
