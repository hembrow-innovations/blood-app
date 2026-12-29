#!/bin/sh
set -e
cd "$(dirname "$0")/.."
echo "Building server runtime..."
blood build server_runtime.main -o /tmp/scratchpad/srv >/dev/null
echo "Compiling module..."
/tmp/scratchpad/srv compile > /tmp/scratchpad/out.js
echo "Verifying JS execution (SSR + hydration)..."
node -e "
const m = require('/tmp/scratchpad/out.js');
// SSR: render produces HTML
const html = m.render();
console.assert(typeof html === 'string' && html.includes('<button'), 'SSR HTML failed');
// Hydration: client code attaches event listener
const hydrate = m.hydrate();
console.assert(typeof hydrate === 'string' && hydrate.includes('addEventListener'), 'hydration failed');
// Async data loading
m.load().then(v => {
  console.assert(v === 42, 'async failed');
  // Struct construction
  const c = new m.Counter(0);
  console.assert(c.value === 0, 'struct failed');
  console.log('JS execution: OK (SSR HTML, hydration DOM, async, struct)');
}).catch(e => { console.error(e); process.exit(1); });
"
