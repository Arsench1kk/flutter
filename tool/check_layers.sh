#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
violations=$(grep -rl 'package:http' lib | grep -Ev '^lib/core/api/|_repository\.dart$' || true)
if [ -n "$violations" ]; then
  printf '%s\n' "$violations"
  exit 1
fi
