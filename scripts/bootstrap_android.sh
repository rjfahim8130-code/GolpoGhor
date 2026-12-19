#!/usr/bin/env bash
# Run from project root (where pubspec.yaml is).
set -euo pipefail
if ! command -v flutter >/dev/null; then
  echo "Flutter SDK লাগবে। ইনস্টল করে PATH-এ যোগ করুন।"
  exit 1
fi
if [ ! -f pubspec.yaml ]; then
  echo "প্রজেক্ট রুটে চালান (pubspec.yaml যেখানে)"
  exit 1
fi
echo "==> flutter create (android platform merge)"
flutter create . --project-name golpoghor --org com.golpoghor --platforms=android
echo "==> Done. এখন android/ ফোল্ডার কমিট করতে পারেন।"
echo "    git add android && git commit -m 'Add android platform'"
