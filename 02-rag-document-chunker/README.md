# Module 02: RAG Document Chunker & Token Estimator (TypeScript)

A zero-dependency, strictly typed TypeScript utility for splitting long enterprise documents into **sentence-aware, overlapping RAG chunks** with token estimation and XML `<context>` citation formatting.

## Why Overlapping Chunking Matters in RAG
- **Protects Context Windows & Budgets:** Large PDFs (100–600+ pages, similar to my live Firefox extension [GimmeSummary](https://addons.mozilla.org/en-US/firefox/addon/gimmesummary-pdf-summarizer/)) must be split cleanly before embedding or prompting.
- **Preserves Meaning Across Boundaries:** Sentence-boundary splitting + configurable character overlap ensures critical rules (such as numbers or conditions at the end of a paragraph) are not sliced in half.
- **Fact-Grounded Citations:** `buildGroundedContext()` wraps chunks in structured `<excerpt source="..." tokens="...">` XML tags designed for anti-hallucination system prompts (pairs directly with [`01-claude-101-prompts/hr-rag-policy-assistant.md`](../01-claude-101-prompts/hr-rag-policy-assistant.md)).

## Key Exports (`chunker.ts`)
- `estimateTokens(text)` — Fast token budget estimator (~4 chars/token).
- `chunkDocument(rawText, options)` — Sentence-aware overlapping text splitter with input validation.
- `buildGroundedContext(chunks)` — Formats retrieved excerpts into citation-ready XML `<context>` blocks.

## Run Locally (Node.js 22.6+)
```bash
npm run demo:chunker
```
