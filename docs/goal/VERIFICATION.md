# Blood Web Verification

## Environment
- Host: macOS (arm64)
- Blood: 0.0.26
- Clang: 21 (Xcode Command Line Tools)
- Node: v26.15.1 (test oracle only)

## Commands
- check: BLOOD_NO_VERDICT_CACHE=1 blood --frozen check
- test: BLOOD_NO_VERDICT_CACHE=1 blood --frozen test --release
- lint: blood --frozen lint
- build: blood --frozen build

## Results
- 2026-12-30: `BLOOD_NO_VERDICT_CACHE=1 blood --frozen check` -> ok
- 2026-12-30: `BLOOD_NO_VERDICT_CACHE=1 blood --frozen test --release` -> listed=0 picked=229 executed=229 passed=229 failed=0 skipped=0 refused=0
- 2026-12-30: `blood --frozen lint` -> advice/warnings only (no errors)
- 2026-12-30: `blood --frozen build` -> workspace root requires entry; package entries build successfully (cli.main, server_runtime.main)
- 2026-12-30: `blood-web agent sync --check` -> ok
- 2026-12-30: scaffold smoke test -> check/test/build/run passed
- 2026-12-30: `./scripts/browser_smoke.sh` -> Browser smoke: OK (native SSR, hydration, route, server function)

## Reconciled run — 2026-12-30

These results supersede any broad “all checks pass” statement above. They apply to the current working tree, including uncommitted changes; they are not a clean-room or release-candidate result.

- `BLOOD_NO_VERDICT_CACHE=1 blood --frozen check` -> `ok: check`.
- Latest sequential `BLOOD_NO_VERDICT_CACHE=1 blood --frozen test --release` -> `listed=0 picked=308 executed=308 passed=308 failed=0 skipped=0 refused=0`; `blood test --list` independently discovers 308. An earlier concurrent invocation was rejected as a superseded K2 run and is not counted as evidence.
- `blood --frozen lint` -> exit 1 with the warnings/advice visible in the command output; this gate is **not passing**.
- Latest `blood --frozen build` -> `ok: built blood_web.main -> blood_web`; `./blood_web version` -> `blood-web 0.1.0`; `./blood_web agent sync --check` -> ok. The previous root-package failure is resolved (`BW-011`).
- `blood build server_runtime.main -o /private/var/folders/8n/_by5jpf16x34d49_qwgf_9wr0000gn/T/opencode/server-runtime-after-root` -> built successfully after the root-package change. The CLI is now built through the root `blood_web.main` entry, not the old `cli.main` quickstart.
- `blood check packages/bundler/lib.blood && blood test bundler --show-output` -> check passed; 16/16 bundler tests passed. `blood lint main.blood packages/cli/lib.blood packages/bundler/lib.blood` -> `ok: 0 lint findings`.
- Revised external minifier oracle (temporary files under `/private/var/folders/8n/_by5jpf16x34d49_qwgf_9wr0000gn/T/opencode/bundler-oracle*`): `node --check` passed for original and minified classic Scripts; both executions printed `semantic-check:ok`; sizes were 1587 and 1435 bytes. Cases include nested templates, division followed by `//*`, U+2028 line comments, U+2029 block-comment ASI, division followed by regex/slash-containing strings, `<!--`/`-->` comments, initial hashbang, templates and UTF-8. This is a Node test oracle, not a framework dependency.
- `./scripts/browser_smoke.sh` -> `Browser smoke: OK` for its installed Google Chrome route set. This is Chromium-only evidence and does not satisfy the Chromium/Firefox/WebKit matrix or erase `ISSUES.md` source-policy findings.
- Reference snapshots in ignored `.blood/artifacts/reference-docs/`: Next `fd7df44bca5dd2e51be4d350933dc6f8ad5ffc4ba974a991d4fd396216fd43df`; React `98122b1e5923fc7b61aca277c00c5619d4fde43deaa410415e5d81f1d7fc50db`; TanStack Router `0586624fd18dea86e4dd167b3f5e8b4e368ff53f4374107bd1e4c70a02767a50`; TanStack Start `b1ab41c8e04f9253f1b790eff6ed53bf9b8b585df2831de52c44aa88e3f42c5e` (all SHA-256).
