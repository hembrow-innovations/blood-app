# Blood Web Goal Status

## Current phase
Phase 0 evidence reconciliation plus Phase 2/3/4/5 foundations (in progress). No Definition of Done item is currently verified complete.

## Active requirement IDs
- `SETUP-01`–`SETUP-04`: repository and toolchain evidence requires reconciliation.
- `ARCH-01`–`ARCH-04`: compiler semantics, isolation, browser hosts, and incremental correctness.
- `COMP-01`–`COMP-05`, `ROUTE-01`–`ROUTE-02`, `DATA-01`–`DATA-02`, `SERV-01`–`SERV-02`: existing vertical slices are not completion evidence for the full contracts.
- `BUILD-01`–`BUILD-06`: current focus is `BUILD-03` minifier correctness and honest build evidence.
- `VERIFY-01`–`VERIFY-09`, fixed constraints §2.1–§2.4, and `DOD-01`–`DOD-12`: open.

## Reconciliation — 2026-12-30
- Actual `BLOOD_NO_VERDICT_CACHE=1 blood --frozen check`: `ok: check`.
- Latest sequential `blood --frozen build`: `ok: built blood_web.main -> blood_web`; `BLOOD_NO_VERDICT_CACHE=1 blood --frozen check`: `ok: check`; `BLOOD_NO_VERDICT_CACHE=1 blood --frozen test --release`: `listed=0 picked=308 executed=308 passed=308 failed=0 skipped=0 refused=0`.
- `blood --frozen lint`: exit 1 with remaining warnings/advice in other packages; the earlier statement that all checks pass is withdrawn. Root/CLI/bundler focused lint reports zero findings. Full output: `.blood/artifacts/lint-current.log`.
- `PARITY.md` now pins Next.js 16.5.3, TanStack Start 1.170.3, TanStack Router 1.172.1, and React 19.3.1 and contains grouped traceability rows. Fine-grained decomposition and all implementation evidence remain incomplete, so Phase 0 is not complete.
- At resume, six tracked files and `scripts/clean_room.sh` were already modified/untracked. The remaining unrelated changes in `examples/kitchen-sink`, `packages/build`, `packages/rendering`, `packages/server-runtime`, and `scripts/clean_room.sh` have unresolved review findings and are excluded from the verified commit.
- `BUILD-03` minifier unit: 16 focused tests pass; a temporary external Node Script oracle parses and executes original/minified output identically, including nested templates, Unicode terminators, division followed by comments/regex/strings, legacy HTML comments, and hashbang lines. Final independent review found no remaining concrete corruption in the conservative algorithm; `BW-002` is resolved without closing the rest of `BUILD-03`. Placeholder bundling/tree-shaking/source-map helpers found in the uncommitted work were excluded rather than presented as evidence.
- Open defects are tracked in `docs/goal/ISSUES.md`; passing unit tests do not close them without behavioral regression coverage.

## Historical implementation inventory (not completion evidence)
- Compiler: tokenizer, expressions, multi-statement functions, structs, enums, async, closures, impl blocks, type aliases, diagnostics, name resolution, type checking, generics, ownership, cache key, cache hit, invalidation, determinism, VLQ source maps, CompiledModule, compile_component, compile_match, tests
- Component: VNode, render-to-string, reconciliation with children diffing, state, effect, context, ref, error boundary, memo, transition, deferred, suspense, portal, lazy, island, loading, template, client-only, server component, hydration helper, DOM JS generation, tests
- Rendering: SSR, chunks, revalidation, hydration marker, metadata, selective hydration, PPR shell, CSP nonce, OG, robots, sitemap, JSON-LD, canonical, viewport, tests
- Router: segmentation, dynamic, matching, param extraction, path building, websocket, conflict, i18n, trailing slash, base path, redirect, not-found, forbidden, unauthorized, route groups, parallel slots, intercepting, catch-all, optional catch-all, route handler, typed routes, param names, tests
- Data: JSON encode/decode, cache, endpoints, form actions, SSE, cookies, memo/dedup/single-flight/SWR/cache tags/revalidation/draft/preview/CSRF/origin/upload/safe-redirect/path-safe/loader/action/mutation/RPC limits, server registry, tests
- Server-runtime: production server, health, log, generated JS, compiled module serving, middleware, size limit, CORS, compression, graceful shutdown, content type, host validation, forwarded proto, timeout, connection draining, trusted proxy, websocket, HTTP/2, HTTPS, server function dispatch, tests
- Styling: scoping, minify, font preload, srcset, inline svg, tests
- Bundler: minify, hash, asset url, etag, tests
- Config: default, validate, merge, spa mode, log level, public env name, valid port, env file, tests
- CLI: create, doctor, version, setup, build, start, dev, preview, analyze, bench, upgrade, e2e, check, test, agent sync, agent sync --check, source policy, tests
- 16 packages with real implementations/tests
- JS execution verified via Node (SSR, hydration, async, struct, source map)

## Next actions
Continue type system, component reactivity/reconciliation, router typing, data/RPC, build tooling.
- Implemented Blood-owned agent sync, setup, doctor, project scaffolder, and source-policy scan in CLI.
- Added templates/agent and templates/starter declarative assets.
- Strengthened compiler backend: mut keyword, comparison operators, assignment statements, while loops, struct construction, destructuring constructor, browser smoke verification.
- Wired native SSR hydration walking skeleton: `/`, `/about`, `/api/hello`; generated module with Counter/render/inc/hydrate/load; browser smoke verifies STATUS:1.
- Phase 2 compiler semantic foundations: LoweredModule, lower_module/function/expr, boundary checks, improved source maps; wired through component rendering and routing with tests.
- Phase 3 client foundations: reactive counter runtime compiled from Blood, server/client composition route, browser smoke verifies COUNT:1.
- Phase 4 vertical slice: typed dynamic route `/users/{id}`, server function `/api/fn/{name}`, file-backed cache with invalidation, loader/action/mutation endpoints, router file-route helper; browser smoke covers all.
- Streaming/Suspense vertical slice: `/streaming` and `/sse`, rendering suspense/stream/recovery helpers, browser smoke verifies resolved chunks and recovery.
- Reconciliation vertical slice: keyed list reconciliation with state recovery and effect cleanup; browser smoke verifies `RECONCILE:Item 2: 1`.
- Component state/effects vertical slice: stateful component with effects and cleanup; browser smoke verifies `STATEFUL:State: 1`.
- Transitions/deferred/optimistic vertical slice: transition state updates; browser smoke verifies transition output.
- Context and external store vertical slice: provider/consumer with store updates; browser smoke verifies context and store.
- Client-only SPA vertical slice: client-side routing renders Home; browser smoke verifies SPA.
- Kitchen-sink conformance example: standalone workspace exercising routing, data, rendering, styling, and native server.
- Styling vertical slice: scoped CSS and asset hashing helpers plus browser-verified computed style.
- Deployment adapter vertical slice: native server, static export, container Dockerfile, serverless handler, and browser-verified static export.
- Metadata/SEO and dev-server HMR vertical slice: metadata document, canonical/OG/JSON-LD, HMR event stream, and browser verification.
- Islands and partial prerendering vertical slice: lazy island boundary and PPR hole resolution with browser verification.
- Static site generation and incremental regeneration vertical slice: cached generation, time revalidation, on-demand invalidation.
- Middleware vertical slice: middleware pipeline, request context, logging, tracing, metrics, error response, health/readiness.
- Production HTTP vertical slice: deflate compression, byte ranges, graceful shutdown protocol, draining health checks, and protocol smoke verification.
- Server action vertical slice: POST action with CSRF origin check, validation, pending/result handling, and browser smoke verifies `ACTION:action:Hello, Ada`.
- Forms vertical slice: validated form submission with required/email checks and browser verification.
- Compiler typed IR vertical slice: IrType/IrExpr/IrFunction/IrModule, semantic lowering, differential smoke verifies generated behavior.
- Production compiler semantic pipeline: HIR, run_semantic_pipeline, optimization, and wiring through component rendering, routing, and server functions.
