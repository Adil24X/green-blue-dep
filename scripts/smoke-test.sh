#!/usr/bin/env bash
set -euo pipefail
EXPECTED="${1:-}"
BODY="$(curl --fail --silent http://localhost:8080/)"
echo "$BODY"
if [[ -n "$EXPECTED" ]]; then grep -q "\"version\":\"${EXPECTED}\"" <<< "$BODY" || { echo 'Unexpected version'; exit 1; }; fi
curl --fail --silent http://localhost:8080/health
echo 'Smoke test passed.'
