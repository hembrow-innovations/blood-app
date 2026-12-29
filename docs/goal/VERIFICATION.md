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
(pending)
