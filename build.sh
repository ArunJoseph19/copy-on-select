#!/bin/bash
# Build CopyOnSelect.app into ~/Applications and restart it.
set -euo pipefail
cd "$(dirname "$0")"
APP="$HOME/Applications/CopyOnSelect.app"
pkill -x CopyOnSelect 2>/dev/null || true
mkdir -p "$APP/Contents/MacOS"
swiftc -O -swift-version 5 main.swift -o "$APP/Contents/MacOS/CopyOnSelect"
cp Info.plist "$APP/Contents/Info.plist"
codesign --force --sign - --identifier local.copy-on-select "$APP"
open "$APP"
echo "Built and started $APP"
