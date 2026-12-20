#!/usr/bin/env bash
# Builds the frontend and serves the production build on :3100 against the local API (for tools/lighthouse.sh).
set -euo pipefail
cd "$(dirname "$0")/../frontend"
pid=$(ss -ltnp 2>/dev/null | grep ':3100 ' | grep -o 'pid=[0-9]*' | cut -d= -f2 || true)
[ -n "$pid" ] && kill "$pid" && sleep 2
export NEXT_PUBLIC_BASE_API_URL="${NEXT_PUBLIC_BASE_API_URL:-http://localhost:8001/api/v1}" NEXT_PUBLIC_SITE_URL=http://localhost:3100 ALLOW_LOCAL_IMAGES=1
npm run build 2>&1 | grep -E "rror|Compiled|Non-AVIF" || true
nohup npx next start -p 3100 > /tmp/tm-preview.log 2>&1 &
sleep 7; tail -1 /tmp/tm-preview.log
