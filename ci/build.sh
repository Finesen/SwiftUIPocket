#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
plutil -lint SwiftUIPocket.xcodeproj/project.pbxproj
out="$(mktemp -d "${RUNNER_TEMP:-/tmp}/pocket.XXXXXXXX")"
xcodebuild -project SwiftUIPocket.xcodeproj -scheme SwiftUIPocket \
  -configuration Release -destination 'generic/platform=iOS' -sdk iphoneos \
  -derivedDataPath "$out/DerivedData" ARCHS=arm64 ONLY_ACTIVE_ARCH=NO \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  build
app="$out/DerivedData/Build/Products/Release-iphoneos/SwiftUIPocket.app"
test -x "$app/SwiftUIPocket"
plutil -lint "$app/Info.plist"
xcrun vtool -show-build "$app/SwiftUIPocket"
mkdir -p "$out/Payload" dist
ditto "$app" "$out/Payload/SwiftUIPocket.app"
(cd "$out" && /usr/bin/zip -qry SwiftUIPocket.ipa Payload)
python3 ci/verify.py "$out/SwiftUIPocket.ipa" | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
cp "$out/SwiftUIPocket.ipa" dist/SwiftUIPocket.ipa
