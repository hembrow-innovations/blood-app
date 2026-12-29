# ADR-0002: Build the development CLI through the workspace root

- **Date:** 2026-12-30
- **Status:** accepted
- **Requirements:** `SETUP-02`, `BUILD-01`, `VERIFY-02`

## Context

The documented `blood --frozen build` gate failed because the workspace root had no package. Adding a root package also made the old direct `cli.main` binary entry invalid under Blood's root-service rules.

## Decision

The root `blood_web` package owns the default `blood_web.main` executable entry and is included explicitly as workspace member `.`. `packages/cli` is a library. Its command implementation is exposed as `cli.run_command()`, which the root entry calls with explicit capabilities. The generated `/blood_web` binary is ignored.

This is only executable/build wiring. It does not make placeholder `build`, `start`, `dev`, `doctor` or scaffold behavior complete, and it does not change the native server-runtime entry.

## Verification

Run sequentially to avoid toolchain supersession between concurrent Blood invocations:

```sh
blood --frozen build
BLOOD_NO_VERDICT_CACHE=1 blood --frozen check
BLOOD_NO_VERDICT_CACHE=1 blood --frozen test --release
./blood_web version
./blood_web doctor
./blood_web agent sync --check
blood build server_runtime.main -o <temporary-output>
```

The root executable must also return status 1 for an unknown command. Quickstarts use the root build and `./blood_web` path rather than the removed `cli.main` binary entry.
