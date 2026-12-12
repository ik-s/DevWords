#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p .build
python3 scripts/dictionary.py --output .build/terms.txt
swiftc Sources/Terms.swift Tests/DictionaryTests.swift -o .build/test
.build/test .build/terms.txt
