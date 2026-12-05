#!/usr/bin/env bash
# Smoke test for the duplicati-rclone image.
# Called by .github/workflows/docker.yml with the locally built image as $1.
# Checks that rclone is available and the Duplicati web server starts.
set -euo pipefail

IMAGE="$1"
NAME="smoke-test-$$"
PORT=8200

cleanup() {
  echo "--- container logs ---"
  docker logs "$NAME" 2>&1 | tail -n 50 || true
  docker rm -f "$NAME" >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo "Checking rclone binary..."
docker run --rm --entrypoint rclone "$IMAGE" version \
  || { echo "FAIL: rclone does not run"; exit 1; }

echo "Starting Duplicati..."
docker run -d --name "$NAME" -p "$PORT:8200" \
  -e SETTINGS_ENCRYPTION_KEY="smoke-test-key" \
  -e DUPLICATI__WEBSERVICE_PASSWORD="smoke-test-password" \
  "$IMAGE" >/dev/null

for _ in $(seq 1 60); do
  code="$(curl -s -o /dev/null -w '%{http_code}' "http://localhost:$PORT/" || true)"
  case "$code" in
    2??|3??|401)
      echo "OK:   Duplicati web server responds ($code)"
      echo "Smoke test passed."
      exit 0 ;;
  esac
  sleep 2
done

echo "FAIL: Duplicati web server did not respond on port $PORT"
exit 1
