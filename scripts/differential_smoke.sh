#!/bin/sh
set -e
cd "$(dirname "$0")/.."
echo "Building server runtime..."
blood build server_runtime.main -o /tmp/scratchpad/srv >/dev/null
echo "Compiling differential module..."
/tmp/scratchpad/srv compile > /tmp/scratchpad/diff.js
echo "Running differential assertions..."
node -e "
const m = require('/tmp/scratchpad/diff.js');
console.assert(typeof m.sum === 'function', 'sum missing');
console.assert(m.sum(5) === 10, 'sum failed: ' + m.sum(5));
console.assert(m.sum(0) === 0, 'sum zero failed');
const c = new m.Counter(7);
console.assert(c.value === 7, 'struct failed');
m.load().then(v => {
  console.assert(v === 42, 'async failed');
  console.log('Differential smoke: OK');
}).catch(e => { console.error(e); process.exit(1); });
"
