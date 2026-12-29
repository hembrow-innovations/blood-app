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
console.assert(m.render() === '<button onclick=inc>0</button>', 'render failed');
console.assert(m.hydrate().includes('addEventListener'), 'hydrate failed');
console.assert(m.load().then(v => { console.assert(v === 42, 'async failed'); console.log('JS execution: OK (struct, render, hydrate, async)'); }).catch(e => { console.error(e); process.exit(1); }));
"
