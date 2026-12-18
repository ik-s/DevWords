#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
dir=".build/DevWords.app"
mkdir -p "$dir/Contents/MacOS" "$dir/Contents/Resources"
python3 scripts/dictionary.py --output .build/terms.txt
cp .build/terms.txt LICENSE "$dir/Contents/Resources/"
for arch in arm64 x86_64; do
  swiftc -O -target "$arch-apple-macosx13.0" Sources/Terms.swift Sources/main.swift -o ".build/DevWords-$arch"
done
lipo -create .build/DevWords-arm64 .build/DevWords-x86_64 -output "$dir/Contents/MacOS/DevWords"
cat > "$dir/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.notion.devwords</string>
<key>CFBundleName</key><string>DevWords</string>
<key>CFBundleExecutable</key><string>DevWords</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.4.0</string>
<key>CFBundleVersion</key><string>4</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$dir"
codesign --verify --strict --all-architectures "$dir"
"$dir/Contents/MacOS/DevWords" --self-test
