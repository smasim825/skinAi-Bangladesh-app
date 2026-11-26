#!/usr/bin/env bash
# Run SkinBD Python backend (port 8000) + SkinAI Flutter app together.
# Usage:
#   ./scripts/run_all.sh              # Chrome Web on port 8250 with auto-hot-reload
#   ./scripts/run_all.sh <device-id>  # Any Flutter device (e.g. iPhone 17 simulator UDID)

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKEND_DIR="$ROOT_DIR/backend"
DEVICE="${1:-chrome}"
WEB_PORT="${2:-8250}"
BACKEND_PORT="${BACKEND_PORT:-8000}"
PID_FILE="/tmp/skinai_flutter_${DEVICE}.pid"

cleanup() {
  echo ""
  echo "Stopping backend & watchers..."
  [[ -n "${BACKEND_PID:-}" ]] && kill "$BACKEND_PID" 2>/dev/null || true
  [[ -n "${WATCHER_PID:-}" ]] && kill "$WATCHER_PID" 2>/dev/null || true
  rm -f "$PID_FILE"
}
trap cleanup EXIT INT TERM

echo "Starting SkinBD FastAPI backend on http://127.0.0.1:${BACKEND_PORT}..."
(
  cd "$BACKEND_DIR"
  exec python3 -m uvicorn webhook.server:app --host 127.0.0.1 --port "$BACKEND_PORT" --log-level info
) &
BACKEND_PID=$!

# Wait briefly for /health to respond
for _ in $(seq 1 20); do
  if curl -sf "http://127.0.0.1:${BACKEND_PORT}/health" >/dev/null 2>&1; then
    echo "Backend is healthy at http://127.0.0.1:${BACKEND_PORT}"
    break
  fi
  sleep 0.5
done

# Auto-hot-reload watcher for lib/**/*.dart
(
  last_hash=""
  while true; do
    sleep 1
    if [[ -f "$PID_FILE" ]]; then
      current_hash=$(find "$ROOT_DIR/lib" -name '*.dart' -type f -exec stat -f '%m %N' {} + 2>/dev/null | sort | shasum)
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

cd "$ROOT_DIR"
if [[ "$DEVICE" == "chrome" ]]; then
  echo "Starting Flutter Web on http://localhost:${WEB_PORT} -> API http://127.0.0.1:${BACKEND_PORT}"
  flutter run -d chrome --web-port="$WEB_PORT" \
    --dart-define="API_BASE_URL=http://127.0.0.1:${BACKEND_PORT}" \
    --pid-file="$PID_FILE"
else
  echo "Starting Flutter on device ${DEVICE} -> API http://127.0.0.1:${BACKEND_PORT}"
  flutter run -d "$DEVICE" \
    --dart-define="API_BASE_URL=http://127.0.0.1:${BACKEND_PORT}" \
    --pid-file="$PID_FILE"
fi
