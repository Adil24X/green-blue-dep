#!/usr/bin/env bash
set -euo pipefail
docker rm -f bg-blue bg-green >/dev/null 2>&1 || true
