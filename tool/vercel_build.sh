#!/usr/bin/env bash
set -euo pipefail

FLUTTER_DIR="${HOME}/flutter"
if ! command -v flutter >/dev/null 2>&1; then
  if [ ! -d "$FLUTTER_DIR" ]; then
    echo "Installing Flutter SDK (3.50.1)..."
    git clone --depth 1 -b 3.50.1 https://github.com/flutter/flutter.git "$FLUTTER_DIR"
  fi
  git config --global --add safe.directory "$FLUTTER_DIR" || true
  export PATH="$FLUTTER_DIR/bin:$PATH"
fi

flutter --version
flutter pub get
dart run tool/build_site.dart --base-href=/app/ --out=build/site
