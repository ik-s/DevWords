#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
./scripts/build.sh
stage=$(mktemp -d .build/dmg.XXXXXXXX)
ditto .build/DevWords.app "$stage/DevWords.app"
ln -s /Applications "$stage/Applications"
cp LICENSE "$stage/LICENSE.txt"
hdiutil create -quiet -ov -volname DevWords -srcfolder "$stage" -format UDZO .build/DevWords-macOS.dmg
hdiutil verify .build/DevWords-macOS.dmg
