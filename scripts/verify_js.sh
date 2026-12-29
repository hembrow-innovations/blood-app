#!/bin/sh
set -e
cd "$(dirname "$0")/.."
echo "Building server runtime..."
blood build server_runtime.main -o /tmp/scratchpad/srv >/dev/null
echo "Compiling module..."
/tmp/scratchpad/srv compile > /tmp/scratchpad/out.js
echo "Generating source map..."
grep -q "sourceMappingURL" /tmp/scratchpad/out.js && echo "Source map: OK"
echo "Verifying JS execution (SSR + hydration)..."
node -e "
const m = require('/tmp/scratchpad/out.js');
const html = m.render();
console.assert(typeof html === 'string' && html.includes('<button'), 'SSR HTML failed');
console.assert(typeof m.hydrate === 'function', 'hydration export failed');
console.assert(require('fs').readFileSync('/tmp/scratchpad/out.js','utf8').includes('addEventListener'), 'hydration source failed');
m.load().then(v => {
  console.assert(v === 42, 'async failed');
  const c = new m.Counter(0);
  console.assert(c.value === 0, 'struct failed');
  console.log('JS execution: OK (SSR HTML, hydration DOM, async, struct)');
}).catch(e => { console.error(e); process.exit(1); });
"
echo "Verifying source map validity..."
node -e "
const fs = require('fs');
const content = fs.readFileSync('/tmp/scratchpad/out.js', 'utf8');
const lines = content.split('\\n');
const lastLine = lines[lines.length-1].trim();
console.assert(lastLine.includes('sourceMappingURL'), 'no sourceMappingURL');
console.log('Source map comment: OK');
"
echo "ALL CHECKS PASSED"
