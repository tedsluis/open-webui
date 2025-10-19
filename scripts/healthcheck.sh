#!/bin/bash
# Healthcheck for open-webui Podman container
set -euo pipefail

PORT=${OPENWEBUI_PORT:-8080}
MAX_WAIT=${MAX_WAIT_SECONDS:-120}
SLEEP=2
ELAPSED=0

echo "Waiting for open-webui on http://localhost:${PORT}/ (timeout: ${MAX_WAIT}s)"
while [ $ELAPSED -lt $MAX_WAIT ]; do
  STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:${PORT}/ || true)
  if [ "$STATUS" = "200" ]; then
    echo "open-webui is healthy (HTTP 200)"
    exit 0
  fi
  sleep $SLEEP
  ELAPSED=$((ELAPSED+SLEEP))
done

echo "open-webui healthcheck failed (no HTTP 200 within ${MAX_WAIT}s; last status: ${STATUS:-000})"
exit 1
