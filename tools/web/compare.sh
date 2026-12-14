#!/bin/bash
# Measures GMXML.js against the browser's DOMParser in headless Edge (compare_domparser.html). Laptop, Git Bash
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-$LOCALAPPDATA/Temp/gmx_gmxml_web}/compare"
mkdir -p "$WORK"
PORT=$((20000 + RANDOM % 20000))
python "$ROOT/../GameNetworkingSockets/tools/html5_check/serve.py" "$ROOT" $PORT > "$WORK/serve.log" 2>&1 &
SERVER=$!
sleep 1
echo '{"timeout": 200000, "steps": [{"until": "CMP DONE", "timeout": 180000}]}' > "$WORK/plan.json"
node "$ROOT/tools/web/gx_cdp.mjs" "http://127.0.0.1:$PORT/tools/web/compare_domparser.html" "$(cygpath -w "$WORK")" "$(cygpath -w "$WORK/plan.json")" > /dev/null
kill $SERVER 2>/dev/null
grep -v "CMP DONE" "$WORK/console.txt"
