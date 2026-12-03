#!/bin/bash
# Build CopyOnSelect.app into ~/Applications and restart it.
set -euo pipefail
cd "$(dirname "$0")"
APP="$HOME/Applications/CopyOnSelect.app"
pkill -x CopyOnSelect 2>/dev/null || true
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc -O -swift-version 5 main.swift -o "$APP/Contents/MacOS/CopyOnSelect"
cp Info.plist "$APP/Contents/Info.plist"
cp icon/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
codesign --force --sign - --identifier local.copy-on-select "$APP"
# A rebuild changes the signature, so clear the stale Accessibility entry and ask again.
tccutil reset Accessibility local.copy-on-select >/dev/null 2>&1 || true
open "$APP"
echo "Built and started $APP"
