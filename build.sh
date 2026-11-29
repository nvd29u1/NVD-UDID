#!/bin/bash
# Build NVD UDID 1.0 trên macOS: swiftc trực tiếp -> .app -> codesign adhoc -> IPA.
# Không cần Xcode project: biên dịch 2 file Swift với iOS SDK rồi đóng gói tay.
# LiveContainer ký lại guest khi cài nên ký adhoc là đủ.
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="NVDUDID"
IPA_NAME="NVD-UDID-1.0-VN-pig-adhoc.ipa"

SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
echo "SDK: $SDK"

xcrun -sdk iphoneos swiftc -target arm64-apple-ios15.0 \
  -sdk "$SDK" -O -whole-module-optimization \
  -o "$APP_NAME" Sources/main.swift Sources/UDIDReader.swift \
  -framework UIKit -framework Foundation -framework IOKit -framework CryptoKit

rm -rf Payload "$APP_NAME.app" "$IPA_NAME"
mkdir -p "$APP_NAME.app"
cp "$APP_NAME" "$APP_NAME.app/"
cp Info.plist "$APP_NAME.app/"
cp AppIcon/*.png "$APP_NAME.app/"

codesign --force --sign - "$APP_NAME.app"

mkdir -p Payload
cp -R "$APP_NAME.app" Payload/
ditto -c -k --sequesterRsrc --keepParent Payload "$IPA_NAME"

ls -l "$IPA_NAME"
shasum -a 256 "$IPA_NAME"
