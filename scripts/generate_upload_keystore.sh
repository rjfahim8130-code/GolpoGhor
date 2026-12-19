#!/usr/bin/env bash
# Upload keystore তৈরি (PC বা Termux + openjdk)
set -euo pipefail
OUT="${1:-upload-keystore.jks}"
ALIAS="${2:-upload}"
echo "একটি শক্ত storePassword ও keyPassword মনে রাখুন (হারালে স্টোর আপডেট কঠিন)।"
keytool -genkey -v \
  -keystore "$OUT" \
  -storetype JKS \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias "$ALIAS"
echo "তৈরি: $OUT"
echo "android/key.properties লিখুন (key.properties.example দেখুন)।"
echo "কখনোই keystore বা পাসওয়ার্ড GitHub-এ কমিট করবেন না।"
