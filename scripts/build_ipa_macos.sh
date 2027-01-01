#!/usr/bin/env bash
set -euo pipefail

echo "=== Đang biên dịch & đóng gói ChessEduIOS-iOS17.ipa cho iPhone iOS 17 ==="
xcodebuild \
  -project ChessEduIOS.xcodeproj \
  -scheme ChessEduIOS \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  clean build

rm -rf build/ipa ChessEduIOS-iOS17.ipa
mkdir -p build/ipa/Payload
cp -R build/DerivedData/Build/Products/Release-iphoneos/ChessEduIOS.app build/ipa/Payload/
(cd build/ipa && zip -r -9 ../../ChessEduIOS-iOS17.ipa Payload)

echo "=== Hoàn tất! File đã tạo: $(pwd)/ChessEduIOS-iOS17.ipa ==="
echo "Cài lên iPhone iOS 17 bằng AltStore / Sideloadly / SideStore."
