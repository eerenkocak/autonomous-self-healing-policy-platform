#!/usr/bin/env bash
set -euo pipefail

TARGET_CONTAINER="critical-payment-api"

if ! docker ps --format '{{.Names}}' | grep -q "^${TARGET_CONTAINER}$"; then
    echo "[ERROR] Target container '${TARGET_CONTAINER}' is not running. Start stack with 'docker-compose up -d' first."
    exit 1
fi

echo "============================================================"
echo "[CHAOS MONKEY] Initiating controlled fault injection..."
echo "[CHAOS MONKEY] Terminating target service: ${TARGET_CONTAINER}"
echo "============================================================"

docker stop "${TARGET_CONTAINER}" >/dev/null

echo "[CHAOS MONKEY] Fault injected! Service '${TARGET_CONTAINER}' is now DOWN."
echo "[CHAOS MONKEY] Observe recovery via: docker logs -f autonomous-sre-remediator"
