#!/usr/bin/env bash
set -euo pipefail

echo "[iOS] Cleaning Flutter build and Xcode DerivedData..."
flutter clean
rm -rf ~/Library/Developer/Xcode/DerivedData/*

echo "[iOS] Updating CocoaPods repo and installing pods..."
pushd ios >/dev/null
pod repo update
pod install
popd >/dev/null

echo "[iOS] Done. You can now run: flutter run -d <device> --dart-define=..."


