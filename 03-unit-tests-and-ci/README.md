# Module 03: Automated Unit Tests & GitHub Actions CI/CD

Automated quality verification for the TypeScript RAG document chunker using Node's native test runner (`node:test` + `node:assert/strict`) and a **GitHub Actions CI pipeline** running automatically on every push and Pull Request to `main`.

## What Is Tested (`chunker.test.ts`)
- **Token Estimator:** Empty/whitespace handling and character-to-token rounding.
- **Chunking Boundaries:** Enforcing `maxChunkChars`, metadata consistency, and non-empty outputs.
- **Word-Aligned Overlap:** Verifying that overlap never starts mid-word across chunk boundaries.
- **Input Validation:** Throwing explicit errors when `maxChunkChars <= 0` or `overlapChars >= maxChunkChars`.
- **Grounded XML Formatting:** Verifying `<excerpt id="..." source="..." tokens="...">` citations and empty-context fallbacks.

## Run Locally
```bash
npm test
```

## Automated CI Pipeline (`.github/workflows/ci.yml`)
Every push and Pull Request triggers a matrix run on **Node.js 22 & 24** that executes:
1. `npm test` — All unit tests must pass.
2. `npm run demo:chunker` — Smoke-tests the live RAG chunker demo end-to-end.
