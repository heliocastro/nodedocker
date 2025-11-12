#!/bin/sh
set -e

# Start dockerd in the background
dockerd-entrypoint.sh &
DAEMON_PID=$!

cleanup() {
  echo "Stopping dockerd (PID: $DAEMON_PID)..."
  kill -TERM "$DAEMON_PID" 2>/dev/null || true
  wait "$DAEMON_PID" 2>/dev/null || true
}

trap cleanup EXIT INT TERM

echo "Waiting for Docker daemon to be ready..."
while ! docker info >/dev/null 2>&1; do sleep 0.5; done
echo "Docker daemon is ready."

# Run the requested docker command
exec docker "$@"
