#!/bin/sh
set -e
cd "$(dirname "$0")/.."
echo "Building server runtime..."
blood build server_runtime.main -o /tmp/scratchpad/srv >/dev/null
echo "Starting native server..."
/tmp/scratchpad/srv >/tmp/scratchpad/srv.log 2>&1 &
SRVPID=$!
trap 'kill $SRVPID 2>/dev/null || true; wait $SRVPID 2>/dev/null || true' EXIT
sleep 1
echo "Checking routes..."
curl -sf http://127.0.0.1:3000/about | grep -q "About"
curl -sf http://127.0.0.1:3000/api/hello | grep -qx "Hello, world"
echo "Running browser..."
DOM=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=4000 --dump-dom http://127.0.0.1:3000/ 2>/dev/null)
echo "$DOM" | grep -q "STATUS:1"
DOM2=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=4000 --dump-dom http://127.0.0.1:3000/counter 2>/dev/null)
echo "$DOM2" | grep -q "COUNT:1"
echo "Browser smoke: OK (native SSR, hydration, reactive counter, route, server function)"