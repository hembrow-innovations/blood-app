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
