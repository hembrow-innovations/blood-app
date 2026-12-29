#!/bin/sh
set -e
cd "$(dirname "$0")/.."
echo "Building server runtime..."
blood build server_runtime.main -o /tmp/scratchpad/srv >/dev/null
echo "Compiling module..."
/tmp/scratchpad/srv compile > /tmp/scratchpad/out.js
grep -q "sourceMappingURL" /tmp/scratchpad/out.js
mkdir -p /tmp/scratchpad/browser
cp /tmp/scratchpad/out.js /tmp/scratchpad/browser/out.js
cat > /tmp/scratchpad/browser/index.html <<'HTML'
<!doctype html>
<html><body>
<div id="out">PENDING</div>
<script type="module">
import * as m from './out.js';
const results = [];
try { results.push('RENDER:' + m.render()); } catch (e) { results.push('RENDER_ERROR:' + e); }
try { results.push('HYDRATE:' + m.hydrate()); } catch (e) { results.push('HYDRATE_ERROR:' + e); }
Promise.resolve().then(() => m.load()).then(v => {
  results.push('LOAD:' + v);
  const c = new m.Counter(0);
  results.push('COUNTER:' + c.value);
  document.getElementById('out').textContent = results.join(' | ');
}).catch(e => {
  results.push('LOAD_ERROR:' + e);
  document.getElementById('out').textContent = results.join(' | ');
});
</script>
</body></html>
HTML
python3 -m http.server 8199 --directory /tmp/scratchpad/browser >/tmp/scratchpad/browser_http.log 2>&1 &
H=$!
trap 'kill $H 2>/dev/null || true' EXIT
sleep 1
DOM=$(/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --headless=new --disable-gpu --virtual-time-budget=2000 --dump-dom http://127.0.0.1:8199/index.html 2>/dev/null)
echo "$DOM" | grep -q 'RENDER:&lt;button onclick=inc&gt;0&lt;/button&gt;'
echo "$DOM" | grep -q 'HYDRATE:document.querySelector'
echo "$DOM" | grep -q 'LOAD:42'
echo "$DOM" | grep -q 'COUNTER:0'
echo "Browser smoke: OK"
