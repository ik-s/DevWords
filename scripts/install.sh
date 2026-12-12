#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
dest="$HOME/Applications/DevWords"
if pgrep -x DevWords >/dev/null; then
  echo "메뉴 막대에서 DevWords를 종료한 뒤 다시 실행해 주세요." >&2
  exit 1
fi
./scripts/check.sh
./scripts/build.sh
mkdir -p "$dest"
if [ -e "$dest/DevWords.app" ] || [ -e "$dest/terms.txt" ]; then
  backup=$(mktemp -d "$dest/backup.XXXXXXXX")
  echo "기존 앱과 사전 백업 경로: $backup"
  if [ -e "$dest/terms.txt" ]; then cp "$dest/terms.txt" "$backup/"; fi
  if [ -e "$dest/DevWords.app" ]; then mv "$dest/DevWords.app" "$backup/"; fi
fi
ditto .build/DevWords.app "$dest/DevWords.app"
cp .build/terms.txt "$dest/"
open "$dest/DevWords.app"
