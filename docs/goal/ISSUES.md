# Blood Web Issues

## Open

### BW-001 — Handwritten browser JavaScript is embedded in Blood strings
- **Severity:** critical
- **Requirements:** §2.1, §2.3, `ARCH-03`, `BUILD-02`, `COMP-04`, `DOD-02`
- **Owner area:** client-runtime, rendering, dev-server, server-runtime
- **Evidence:** `packages/rendering/lib.blood` (`stream_chunk`, `hydration_recovery`, `ppr_resolve`), `packages/server-runtime/lib.blood` route HTML, and other browser-script helpers contain hand-authored executable JavaScript rather than compiler lowering from Blood behavior.
- **Impact:** violates the central source-ownership constraint; current browser smoke output cannot be used as compliant framework evidence.
- **Status:** open.

### BW-003 — HTML and streaming renderers permit injection
- **Severity:** high
- **Requirements:** `COMP-05`, `SERV-02`, `VERIFY-06`
- **Owner area:** rendering
- **Reproduction:** metadata, Open Graph, canonical URLs, sitemap entries, Suspense/PPR content and IDs are interpolated without context-appropriate HTML, attribute, JavaScript-string, or JSON escaping. For example, a title containing `</title><script>…` changes document structure.
- **Status:** open.

### BW-005 — Clean-room script is not clean-room acceptance
- **Severity:** high
- **Requirements:** `VERIFY-08`, §2.1 repository tooling
- **Owner area:** verification / CLI
- **Evidence:** untracked `scripts/clean_room.sh` runs in the existing working tree, uses an external prebuilt `/tmp/scratchpad/blood-web`, does not create a fresh checkout or clear verdict caches, and omits most acceptance lanes. It also adds shell-based repository tooling despite the Blood-owned tooling requirement.
- **Status:** open; the script must not be presented as `VERIFY-08` evidence.

### BW-006 — Build options and CLI build success are labels rather than artifacts
- **Severity:** high
- **Requirements:** `BUILD-01`, `BUILD-03`, §2.4
- **Owner area:** build, bundler, CLI
- **Evidence:** uncommitted `packages/build/lib.blood` changes only add step-name strings and a colon-delimited configuration label. The build package has no compiler/bundler dependencies. `blood-web build` only prints `blood-web build: ok`; `build_manifest` has no artifacts/hashes/maps and omits `minify`.
- **Status:** open; no production-build completion claim is permitted.

### BW-007 — `production_wiring` is a no-op
- **Severity:** high
- **Requirements:** `SERV-01`, `VERIFY-05`, `VERIFY-06`, §2.4
- **Owner area:** server-runtime
- **Evidence:** uncommitted `production_wiring` discards every helper result and returns an empty string; `main` discards it before `http.serve(3000u16)`. Its test only asserts the empty string. It cannot configure host validation, CORS, compression, TLS/HTTP2, limits, proxies, WebSockets, draining or middleware.
- **Status:** open; the no-op must not be used to silence unwired-export lint or as production evidence.

### BW-008 — PPR integration and its smoke assertion do not test streaming resolution
- **Severity:** high
- **Requirements:** `COMP-04`, `VERIFY-04`, §2.4
- **Owner area:** rendering, server-runtime, browser verification
- **Evidence:** `/ppr` returns one complete body with fallback and resolver adjacent, with no delay/stream/failure path. An unrelated later script writes `PPR:resolved`; the smoke checks only that label and not the hole DOM. Multiple resolvers also redeclare top-level `const __p` across classic scripts.
- **Status:** open, independently of the injection/source-policy findings in `BW-001` and `BW-003`.

### BW-009 — Production server unconditionally exposes development HMR code
- **Severity:** medium
- **Requirements:** `ARCH-02`, `BUILD-02`, `SERV-01`
- **Owner area:** server-runtime, dev-server
- **Evidence:** uncommitted `packages/server-runtime/package.blood` adds a direct dev-server dependency with broad capabilities so existing `/hmr` and `/hmr-events` production routes compile. Development modules should be composed by the development server, not shipped unconditionally in production.
- **Status:** open.

### BW-010 — Kitchen-sink CSS behavior has no direct regression test
- **Severity:** medium
- **Requirements:** `BUILD-04`, `VERIFY-04`
- **Owner area:** kitchen-sink example, styling
- **Evidence:** the uncommitted style interpolation makes CSS observable, but kitchen-sink tests do not request `/` or check the scoped rule/class. Existing computed-style smoke targets a different server-runtime route.
- **Status:** open; add an HTTP assertion and a kitchen-sink browser computed-style check.

## Resolved

### BW-002 — JavaScript minifier changed program semantics
- **Severity:** critical
- **Requirements:** `BUILD-03`, `VERIFY-03`
- **Owner area:** bundler
- **Original defect:** global whitespace replacement changed string/template/regexp contents, line-comment handling was token based, and newline removal could change automatic semicolon insertion.
- **Review findings fixed:** independent reviewers successively reproduced nested-template corruption, `//*` after division, missing U+2028/U+2029 handling, division followed by regexp/strings, classic HTML comments containing `/*`, and a hashbang containing `/*`. Each case received a regression before resolution.
- **Resolution:** the Blood-owned scanner now preserves quoted data and all four JavaScript line terminators; conservatively preserves interpolated templates through end of input, slash-containing lines through end of line, classic HTML comment lines, and the initial hashbang line; and replaces block comments with token-separating whitespace while retaining line terminators.
- **Verification:** focused check/lint pass; 16/16 bundler tests and 308/308 sequential repository release tests pass with zero skipped/refused. Node 26.15.1 independently parsed original/minified classic Scripts and both printed `semantic-check:ok` for the complete case set (1587 to 1435 bytes). Final independent read-only review found no remaining concrete semantic corruption in the current algorithm and examined valid-JavaScript cases.
- **Scope:** this is a concrete review/execution result, not a formal proof. Reduced compression is intentional. `BUILD-03` remains partial because aggressive identifier/syntax/constant minification, module graphs, chunking, tree shaking and bundle source maps are incomplete.

### BW-004 — Saved verification evidence was stale and parity tracking was absent
- **Severity:** high
- **Requirements:** §3.2, §9, `VERIFY-02`
- **Owner area:** goal evidence
- **Original defect:** `STATUS.md` claimed all checks passed despite lint exiting 1, and `PARITY.md` had no versions or rows.
- **Resolution:** current command results and the lint failure are recorded explicitly. `PARITY.md` now records Next.js 16.5.3, TanStack Start 1.170.3, TanStack Router 1.172.1 and React 19.3.1, official documentation links, and grouped Next/Start/Router/React traceability rows with honest `partial`/`open` status. Official documentation snapshots and SHA-256 hashes are under ignored `.blood/artifacts/reference-docs/`.
- **Scope:** fine-grained capability decomposition and implementation evidence remain tracked by the matrix; no row is claimed done.

### BW-011 — Root `blood --frozen build` gate failed
- **Severity:** high
- **Requirements:** `VERIFY-02`, `SETUP-02`
- **Owner area:** workspace/build/CLI
- **Original defect:** the workspace root had no package, so the documented root build exited 2.
- **Resolution:** added root `package.blood`/`main.blood`, registered `.` in `workspace.blood`, made `packages/cli` a library, extracted `cli.run_command()` for both entries, granted explicit capabilities, and ignored the generated `/blood_web` binary.
- **Verification:** sequential root build passed as `ok: built blood_web.main -> blood_web`; full check passed; 308/308 release tests passed with zero skipped/refused; focused root/CLI/bundler lint has zero findings. The built executable prints `blood-web 0.1.0`, returns 1 for an unknown command, and passes `agent sync --check`.
