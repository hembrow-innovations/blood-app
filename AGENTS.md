# blood-app

## Project instructions

- `GOAL.md` is the authoritative Blood Web implementation and verification contract. Run it with OpenCode's built-in `/goal <objective>` runner; do not override that runner with a custom project command.
- This repository implements Blood Web, a full-stack web framework in the Blood programming language.
- All framework, application, server, component, test, build, scaffolding, and tooling source is Blood or declarative data/documentation. No handwritten JavaScript/TypeScript or WebAssembly/browser binary payloads.
- Run relevant checks before finishing changes.

## Setup, build, test, lint, formatting

- Toolchain: Blood 0.0.26 (pinned in `workspace.blood`).
- Requires Clang 16+ (available via Xcode Command Line Tools).
- Install/fetch dependencies: `blood pkg fetch` (offline: `BLOOD_OFFLINE=1`).
- Typecheck: `BLOOD_NO_VERDICT_CACHE=1 blood --frozen check`
- Tests: `BLOOD_NO_VERDICT_CACHE=1 blood --frozen test --release`
- Lint: `blood --frozen lint`
- Build: `blood --frozen build`
- Package-specific builds: `blood build <member>.main -o ./out` as needed.
- Sanitizer lanes: `blood test --asan/--tsan/--ubsan`.
- Guarded tests: `blood test --guard`.
- Benchmarks: `blood bench`.
- Fuzzing: `blood test --fuzz --seed <n>` with replay tokens.
- Doctor/setup: `blood-web doctor`, `blood-web setup` (machine-readable, nonzero on failure, idempotent).
- Agent sync: `blood-web agent sync` and `blood-web agent sync --check`.

## Architecture

- Packages under `packages/`: compiler, component, client-runtime, server-runtime, router, data, rendering, bundler, dev-server, build, cli, config, styling, testing, adapter, plugin.
- Separate server/shared/client module graphs with compile-time boundary checks.
- Framework-owned Blood-to-JavaScript compiler (no React/Next/TanStack/Node/Vite/webpack/esbuild/SWC/Babel/TS).
- Native Blood HTTP server via `http` package; browser runtime lowered to JS by compiler.

## Source policy

- No handwritten `.js/.jsx/.ts/.tsx/.mjs/.cjs/.d.ts` anywhere except generated output directories.
- Generated JS confined to ignored build-output dirs or reproducible compiler test fixtures with provenance manifest.
- No `.wasm` or WebAssembly loading in browser output.
- JavaScript may exist only as compiler output.

## Verification

- Source-policy scan of entire repo except `.git` and declared generated dirs.
- Clean-build byte equality and parallel determinism.
- Real browser tests in Chromium/Firefox/WebKit.
- Performance budgets vs Next.js/TanStack Start references.

## Git commit and push policy

- Create a small local Git commit after every completed, verified logical unit of work. Include its tests, documentation, and `docs/goal/` state updates in the same commit where applicable.
- Before every commit, run the relevant checks, review the staged diff, and exclude secrets, generated artifacts, unrelated user changes, and known-failing work.
- Keep `origin` pointed at `https://github.com/hembrow-innovations/blood-app.git` and keep the current branch tracking its corresponding upstream branch.
- After every commit, check `git rev-list --count @{upstream}..HEAD` when an upstream exists. If the result is greater than `20` (21 or more commits ahead), push the current branch to its upstream with a normal `git push`; a successful push resets the ahead count to zero.
- If the branch has no upstream but `origin` exists, use `git push -u origin <current-branch>` when publishing that branch under this policy. The initial publication of `main` is explicitly authorized.
- The commits and routine pushes described here have standing user authorization and need no additional approval. Do not force-push, rewrite published history, push release tags, deploy, or create remote releases under this policy; those require separate authorization.
- If a push fails, do not rewrite history to force it through. Fetch and integrate remote changes safely, resolve ordinary failures, and retain local commits until a normal push succeeds.
