#!/bin/sh
set -e
cd "$(dirname "$0")/.."
blood build server_runtime.main -o /tmp/scratchpad/srv >/dev/null
/tmp/scratchpad/srv compile > /tmp/scratchpad/out.js
node -e "
const m = require('/tmp/scratchpad/out.js');
console.assert(m.add(2,3) === 5, 'add failed');
console.assert(new m.Point(1,2).x === 1, 'struct failed');
console.log('JS execution: OK');
"
