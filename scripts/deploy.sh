#!/usr/bin/env bash
set -euo pipefail
COLOR="${1:-green}"; VERSION="${2:-2.0.0}"
[[ "$COLOR" == blue || "$COLOR" == green ]] || { echo 'Usage: deploy.sh blue|green VERSION'; exit 2; }
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
IMAGE="blue-green-lab:${VERSION}"
docker build -t "$IMAGE" ./app
NET="$(docker inspect -f '{{range $k,$v := .NetworkSettings.Networks}}{{$k}}{{end}}' "$(docker compose ps -q proxy)")"
docker rm -f "bg-${COLOR}" >/dev/null 2>&1 || true
docker run -d --name "bg-${COLOR}" --network "$NET" -e "APP_VERSION=${VERSION}" "$IMAGE" >/dev/null
for i in $(seq 1 20); do
  if docker exec "bg-${COLOR}" python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:5000/health')" >/dev/null 2>&1; then break; fi
  if [[ "$i" == 20 ]]; then echo 'Health gate failed; traffic not switched.'; docker logs "bg-${COLOR}"; exit 1; fi
  sleep 2
done
printf 'upstream active_app { server bg-%s:5000; }\n' "$COLOR" > nginx/active.conf
docker compose exec -T proxy nginx -s reload
echo "$COLOR" > .last-good-color
echo "Traffic switched to ${COLOR} (${VERSION})."
