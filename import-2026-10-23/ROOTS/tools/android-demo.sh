#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
roots_runtime="$(cd ../.. && pwd)/.tooling"
export JAVA_HOME="$roots_runtime/java21/Contents/Home"
export ANDROID_HOME="$roots_runtime/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export GRADLE_USER_HOME="$roots_runtime/gradle"
export PUB_CACHE="$roots_runtime/pub-cache"
export XDG_CONFIG_HOME="$PWD/.tooling/config"
export FLUTTER_SUPPRESS_ANALYTICS=true
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$PATH"
case "${1:-install}" in
  build) exec .tooling/flutter/bin/flutter --no-version-check build apk --debug ;;
  install)
    adb reverse tcp:8080 tcp:8080
    adb install -r build/app/outputs/flutter-apk/app-debug.apk
    adb shell am start -n com.roots.community.roots_app/.MainActivity
    ;;
  *) echo 'Usage: bash tools/android-demo.sh [build|install]' >&2; exit 1 ;;
esac
