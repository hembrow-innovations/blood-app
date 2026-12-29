#!/bin/sh
set -e
cd "$(dirname "$0")/.."
echo "Building server runtime..."
blood build server_runtime.main -o /tmp/scratchpad/srv >/dev/null
echo "Starting native server..."
rm -f /tmp/scratchpad/blood-web-cache.txt
rm -f /tmp/scratchpad/ssg-cache.txt
/tmp/scratchpad/srv >/tmp/scratchpad/srv.log 2>&1 &
SRVPID=$!
trap 'kill $SRVPID 2>/dev/null || true; wait $SRVPID 2>/dev/null || true' EXIT
sleep 1
echo "Checking routes..."
curl -sf http://127.0.0.1:3000/about | grep -q "About"
curl -sf http://127.0.0.1:3000/users/42 | grep -qx "user:42"
curl -sf http://127.0.0.1:3000/api/fn/greet | grep -q "Hello"
curl -sf http://127.0.0.1:3000/api/cache/foo | grep -qx "computed:value-foo"
curl -sf http://127.0.0.1:3000/api/cache/foo | grep -qx "cached:value-foo"
curl -sf http://127.0.0.1:3000/api/invalidate/foo | grep -qx "invalidated:foo"
curl -sf http://127.0.0.1:3000/api/loader/42 | grep -q "loaded"
curl -sf -X POST -d 'name=Ada' http://127.0.0.1:3000/api/action/greet | grep -qx 'action:Hello, Ada'
curl -sf http://127.0.0.1:3000/api/mutation/bar | grep -qx "mutation:bar"
curl -sf http://127.0.0.1:3000/api/hello | grep -qx "Hello, world"
echo "Running browser..."
DOM=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=4000 --dump-dom http://127.0.0.1:3000/ 2>/dev/null)
echo "$DOM" | grep -q "STATUS:1"
DOM2=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=4000 --dump-dom http://127.0.0.1:3000/counter 2>/dev/null)
echo "$DOM2" | grep -q "COUNT:1"
DOM3=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=4000 --dump-dom http://127.0.0.1:3000/streaming 2>/dev/null)
echo "$DOM3" | grep -q "Resolved A"
echo "$DOM3" | grep -q "Resolved B"
echo "$DOM3" | grep -q "RECOVERY:ok"
DOM4=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=6000 --dump-dom http://127.0.0.1:3000/reconcile 2>/dev/null)
echo "$DOM4" | grep -q "RECONCILE:Item 2: 1"
DOM5=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=4000 --dump-dom http://127.0.0.1:3000/action 2>/dev/null)
echo "$DOM5" | grep -q "ACTION:action:Hello, Ada"
DOM6=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=6000 --dump-dom http://127.0.0.1:3000/stateful 2>/dev/null)
echo "$DOM6" | grep -q "STATEFUL:State: 1"
DOM7=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=4000 --dump-dom http://127.0.0.1:3000/styled 2>/dev/null)
echo "$DOM7" | grep -q "STYLE:rgb(255, 0, 0)"
curl -sf http://127.0.0.1:3000/static | grep -q "Static Export"
DOM8=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=4000 --dump-dom http://127.0.0.1:3000/hmr 2>/dev/null)
echo "$DOM8" | grep -q "HMR:app.blood"
DOM9=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=4000 --dump-dom http://127.0.0.1:3000/metadata 2>/dev/null)
echo "$DOM9" | grep -q "META:Metadata Title:Metadata description"
curl -s http://127.0.0.1:3000/http/compression -H 'Accept-Encoding: deflate' -o /tmp/scratchpad/http_compression.bin
python3 -c "import zlib; print(zlib.decompress(open('/tmp/scratchpad/http_compression.bin','rb').read(), -15).decode())" | grep -qx "compression payload"
curl -s -o /dev/null -w "%{http_code}" -H 'Range: bytes=0-4' http://127.0.0.1:3000/http/range | grep -qx "206"
curl -s http://127.0.0.1:3000/http/graceful | grep -qx "graceful:draining"
curl -s http://127.0.0.1:3000/ssg | grep -q "^miss:"
curl -s http://127.0.0.1:3000/ssg | grep -q "^hit:"
curl -s http://127.0.0.1:3000/revalidate/ssg | grep -qx "revalidated"
curl -s http://127.0.0.1:3000/ssg | grep -q "^miss:"
curl -s http://127.0.0.1:3000/http/shutdown | grep -qx "shutdown:accepted"
curl -s -o /dev/null -w "%{http_code}" http://127.0.0.1:3000/http/health | grep -qx "503"
curl -s http://127.0.0.1:3000/http/reset | grep -qx "reset"
curl -s -X POST -d 'name=Ada&email=ada@example.com' http://127.0.0.1:3000/api/form/submit | grep -qx 'form:ok:Ada'
DOM12=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=4000 --dump-dom http://127.0.0.1:3000/form 2>/dev/null)
echo "$DOM12" | grep -q "FORM:form:ok:Ada"
DOM13=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=4000 --dump-dom http://127.0.0.1:3000/context 2>/dev/null)
echo "$DOM13" | grep -q "CONTEXT:Context: provided | Store: 1"
DOM14=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=4000 --dump-dom http://127.0.0.1:3000/transition 2>/dev/null)
echo "$DOM14" | grep -q "TRANSITION:State: 1 | Pending: false | Deferred: 2 | Optimistic: 1"
DOM15=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=4000 --dump-dom http://127.0.0.1:3000/spa 2>/dev/null)
echo "$DOM15" | grep -q "SPA:Home"
curl -s http://127.0.0.1:3000/middleware | grep -q "middleware:auth -> logger -> handler"
curl -s http://127.0.0.1:3000/health | grep -qx "ok"
curl -s http://127.0.0.1:3000/ready | grep -qx "ready"
DOM10=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=4000 --dump-dom http://127.0.0.1:3000/island 2>/dev/null)
echo "$DOM10" | grep -q "ISLAND:loaded"
DOM11=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=4000 --dump-dom http://127.0.0.1:3000/ppr 2>/dev/null)
echo "$DOM11" | grep -q "PPR:resolved"
echo "Browser smoke: OK (native SSR, hydration, reactive counter, reconciliation, state/effects, transitions, context/store, styling, metadata, HMR, islands, PPR, SSG, HTTP, static export, streaming, server action, forms, route, server function)"