#!/usr/bin/env bash
set -e

URL="${1:-http://127.0.0.1:8088/}"

if command -v open >/dev/null 2>&1; then
  open "$URL"
elif command -v xdg-open >/dev/null 2>&1; then
  xdg-open "$URL"
else
  exit 1
fi
