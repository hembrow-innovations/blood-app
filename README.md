# Blood Web

A full-stack web application framework written in the Blood programming language.

## Status

Phase 0-2 foundations in progress. See `docs/goal/STATUS.md`.

## Quick start

```sh
blood pkg fetch
BLOOD_NO_VERDICT_CACHE=1 blood --frozen check
BLOOD_NO_VERDICT_CACHE=1 blood --frozen test --release
blood --frozen build cli.main -o /tmp/scratchpad/blood-web
/tmp/scratchpad/blood-web doctor
```

## Architecture

Packages under `packages/`: compiler, component, client-runtime, server-runtime, router, data, rendering, bundler, dev-server, build, cli, config, styling, testing, adapter, plugin.

## Source policy

No handwritten JavaScript/TypeScript. All JS is compiler output. See AGENTS.md.

## Verification

```sh
./scripts/verify_js.sh
```
