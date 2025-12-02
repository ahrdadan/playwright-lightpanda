#!/usr/bin/env bash
set -euo pipefail

LOG=lightpanda.log

echo "Stopping any existing Lightpanda instance..."
pkill -f lightpanda > /dev/null 2>&1 || true

echo "Starting Lightpanda on 127.0.0.1:9222..."
nohup ./lightpanda serve --host 127.0.0.1 --port 9222 > "$LOG" 2>&1 &

sleep 2

echo "Lightpanda is ready and writing logs to $LOG"
