#!/usr/bin/env bash
# Local APK build for Roblox Studio Mobile (Capacitor wrapper).
# Requires: Node 18+, JDK 17, Android SDK (ANDROID_HOME / ANDROID_SDK_ROOT set).
# On this VM there is NO Java / Android SDK, so the real build runs in
# GitHub Actions — see .github/workflows/build-apk.yml.
# Usage:
#   bash scripts/build-apk.sh            # debug APK
#   bash scripts/build-apk.sh --release  # release APK (unsigned; sign it yourself)
set -euo pipefail
cd "$(dirname "$0")/.."

MODE="debug"
if [[ "${1:-}" == "--release" ]]; then MODE="release"; fi

echo "==> Checking tools..."
node --version
if ! command -v java >/dev/null 2>&1; then
  echo "ERROR: java not found. Install JDK 17 and the Android SDK, or use GitHub Actions."
  echo "See README-APK.md > 'How the APK is built'."
  exit 1
fi
if [[ -z "${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}" ]]; then
  echo "ERROR: ANDROID_HOME / ANDROID_SDK_ROOT is not set."
  exit 1
fi

echo "==> Syncing web app (www/) into the Android project..."
npx cap sync android

echo "==> Building ${MODE} APK with Gradle (first run downloads Gradle + SDK packages)..."
cd android
if [[ "$MODE" == "release" ]]; then
  ./gradlew assembleRelease
  echo "APK: android/app/build/outputs/apk/release/app-release-unsigned.apk"
else
  ./gradlew assembleDebug
  echo "APK: android/app/build/outputs/apk/debug/app-debug.apk"
fi
ls -lh app/build/outputs/apk/*/*.apk
