#!/usr/bin/env bash
set -euo pipefail
COLOR="${1:?Usage: switch.sh blue|green}"
[[ "$COLOR" == blue || "$COLOR" == green ]] || exit 2
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
docker exec "bg-${COLOR}" python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:5000/health')"
printf 'upstream active_app { server bg-%s:5000; }\n' "$COLOR" > nginx/active.conf
docker compose exec -T proxy nginx -s reload
echo "$COLOR" > .last-good-color
echo "Traffic now routes to ${COLOR}."
