#!/usr/bin/env bash
# Builds Flutter Web for Vercel. Output -> build/web (served by vercel.json).
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.44.8}"
FLUTTER_DIR="${FLUTTER_DIR:-/tmp/flutter}"

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter not found; installing $FLUTTER_VERSION to $FLUTTER_DIR"
  rm -rf "$FLUTTER_DIR"
  git clone --depth 1 --branch "$FLUTTER_VERSION" \
    https://github.com/flutter/flutter.git "$FLUTTER_DIR"
  export PATH="$FLUTTER_DIR/bin:$PATH"
fi

flutter --version
flutter config --no-analytics || true
flutter precache --web || true
flutter pub get
flutter build web -t lib/main.dart --release

echo "Build complete -> build/web"
