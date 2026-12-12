#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
./scripts/build.sh
stage=$(mktemp -d .build/dmg.XXXXXXXX)
ditto .build/DevWords.app "$stage/DevWords.app"
ln -s /Applications "$stage/Applications"
cp LICENSE "$stage/LICENSE.txt"
hdiutil create -quiet -ov -volname DevWords -srcfolder "$stage" -format UDZO .build/DevWords-macOS.dmg
# A newly created image can still be locked briefly on hosted macOS runners.
for delay in 1 2 4 8; do
  if hdiutil verify .build/DevWords-macOS.dmg; then exit 0; fi
  sleep "$delay"
done
hdiutil verify .build/DevWords-macOS.dmg
