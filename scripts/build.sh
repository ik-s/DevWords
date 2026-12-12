#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
dir=".build/DevWords.app"
mkdir -p .build
python3 scripts/dictionary.py --output .build/terms.txt
mkdir -p "$dir/Contents/MacOS"
swiftc -O Sources/Terms.swift Sources/main.swift -o "$dir/Contents/MacOS/DevWords"
cat > "$dir/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.notion.devwords</string>
<key>CFBundleName</key><string>DevWords</string>
<key>CFBundleExecutable</key><string>DevWords</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$dir"
codesign --verify "$dir"
