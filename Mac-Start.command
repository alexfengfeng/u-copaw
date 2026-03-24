#!/usr/bin/env bash
set -e

PORTABLE_ROOT="$(cd "$(dirname "$0")" && pwd)"
LAUNCHER="$PORTABLE_ROOT/launch/start_copaw.py"

if [ -x "$PORTABLE_ROOT/runtime/bin/python3" ]; then
  RUNTIME_PYTHON="$PORTABLE_ROOT/runtime/bin/python3"
elif [ -x "$PORTABLE_ROOT/runtime/bin/python" ]; then
  RUNTIME_PYTHON="$PORTABLE_ROOT/runtime/bin/python"
else
  echo "[portable] Missing runtime: $PORTABLE_ROOT/runtime/bin/python3"
  exit 1
fi

if [ ! -f "$LAUNCHER" ]; then
  echo "[portable] Missing launcher: $LAUNCHER"
  exit 1
fi

if [ ! -f "$PORTABLE_ROOT/config/.env" ] && [ -f "$PORTABLE_ROOT/config/.env.template" ]; then
  cp "$PORTABLE_ROOT/config/.env.template" "$PORTABLE_ROOT/config/.env"
fi

export COPAW_PORTABLE_ROOT="$PORTABLE_ROOT"
export PATH="$PORTABLE_ROOT/runtime/bin:$PATH"
export PYTHONUTF8=1

"$RUNTIME_PYTHON" "$LAUNCHER"
