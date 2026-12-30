#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
CURRENT="$(cat .last-good-color 2>/dev/null || echo blue)"
[[ "$CURRENT" == blue ]] && TARGET=green || TARGET=blue
./scripts/switch.sh "$TARGET"
