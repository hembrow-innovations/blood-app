#!/bin/sh
set -e
cd "$(dirname "$0")/.."
echo "Building server runtime..."
blood build server_runtime.main -o /tmp/scratchpad/srv >/dev/null
echo "Compiling module..."
/tmp/scratchpad/srv compile > /tmp/scratchpad/out.js
echo "Verifying JS execution..."
node -e "
const m = require('/tmp/scratchpad/out.js');
// Struct
const p = new m.Point(1, 2);
console.assert(p.x === 1 && p.y === 2, 'struct failed');
// Function
console.assert(m.add(3, 4) === 7, 'add failed');
// Async
m.fetch().then(v => {
  console.assert(v === 3, 'async failed');
  // SSR
  console.assert(m.make_counter() === '<div>0</div>', 'ssr failed');
  console.log('JS execution: OK (struct, function, async, SSR)');
}).catch(e => { console.error(e); process.exit(1); });
"
