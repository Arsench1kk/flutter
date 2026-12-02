#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
if [ ! -f mock/db.local.json ]; then
  cp mock/db.seed.json mock/db.local.json
fi
exec npx --yes json-server@1.0.0-beta.15 mock/db.local.json --host 127.0.0.1 --port 3000
