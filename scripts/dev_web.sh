#!/usr/bin/env bash
# Auto-reloading Flutter Web dev runner for SkinAI Bangladesh.
# Starts Chrome on port 8250 and automatically triggers Hot Reload (SIGUSR1)
# whenever any .dart file inside lib/ changes.

set -euo pipefail

PORT="${1:-8250}"
PID_FILE="/tmp/skinai_flutter_${PORT}.pid"

cleanup() {
  if [[ -n "${WATCHER_PID:-}" ]]; then
    kill "$WATCHER_PID" 2>/dev/null || true
  fi
  rm -f "$PID_FILE"
}
trap cleanup EXIT INT TERM

# Background watcher: poll lib/ mtimes every 1s and send SIGUSR1 on change
(
  last_hash=""
  while true; do
    sleep 1
    if [[ -f "$PID_FILE" ]]; then
      current_hash=$(find lib -name '*.dart' -type f -exec stat -f '%m %N' {} + 2>/dev/null | sort | shasum)
      if [[ -n "$last_hash" && "$current_hash" != "$last_hash" ]]; then
        FLUTTER_PID=$(cat "$PID_FILE" 2>/dev/null || true)
        if [[ -n "$FLUTTER_PID" ]]; then
          kill -USR1 "$FLUTTER_PID" 2>/dev/null || true
        fi
      fi
      last_hash="$current_hash"
    fi
  done
) &
WATCHER_PID=$!

echo "Starting SkinAI Bangladesh on http://localhost:${PORT} with auto Hot Reload..."
flutter run -d chrome --web-port="$PORT" --pid-file="$PID_FILE"
