#!/bin/bash
# Healthcheck for open-webui Podman container
set -e
PORT=8080
STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:$PORT)
if [ "$STATUS" = "200" ]; then
  echo "open-webui is healthy (HTTP 200)"
  exit 0
else
  echo "open-webui healthcheck failed (HTTP $STATUS)"
  exit 1
fi
