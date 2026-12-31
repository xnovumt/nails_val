#!/usr/bin/env bash
set -euo pipefail

FLUTTER_DIR="/tmp/flutter"
STEP="${1:-build}"

if [ "$STEP" = "install" ]; then
  if [ ! -d "$FLUTTER_DIR" ]; then
    echo "Installing Flutter SDK (stable)..."
    git clone https://github.com/flutter/flutter.git -b stable --depth 1 "$FLUTTER_DIR"
  fi
  "$FLUTTER_DIR/bin/flutter" --version
  "$FLUTTER_DIR/bin/flutter" config --enable-web --no-analytics
  exit 0
fi

export PATH="$FLUTTER_DIR/bin:$PATH"
cd val_studio
flutter pub get

DART_DEFINES=()
if [ -n "${SUPABASE_URL:-}" ]; then
  DART_DEFINES+=("--dart-define=SUPABASE_URL=${SUPABASE_URL}")
fi
if [ -n "${SUPABASE_ANON_KEY:-}" ]; then
  DART_DEFINES+=("--dart-define=SUPABASE_ANON_KEY=${SUPABASE_ANON_KEY}")
fi

flutter build web --release "${DART_DEFINES[@]}"
