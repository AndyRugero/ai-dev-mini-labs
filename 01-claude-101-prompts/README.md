# Module 01: Enterprise System Prompts & Claude 101 Notes

Structured prompt templates and enterprise AI patterns distilled from Anthropic's **Claude 101** course and real-world full-stack development workflows.

## Key Engineering Takeaways
- **3-Part Prompt Framework:** Every reliable prompt combines **(1) Setting the stage** (role & audience), **(2) Defining the task** (clear objective), and **(3) Specifying rules** (output format, tone, and guardrails).
- **Projects vs. Skills:** **Projects** store persistent domain knowledge and automatically scale via **RAG up to 10x** when approaching context limits; **Skills** package reusable step-by-step workflows for repeatable tasks.
- **Permission-Safe Connectors:** Workspace connectors strictly respect existing user permissions (zero privilege escalation), and Enterprise Search is governed by organization Owners/admins.
- **Constitutional AI & Critical Review:** Treat AI as a steerable thinking partner — always verify outputs against authoritative sources and automated tests.

## Templates Included
1. [`hr-rag-policy-assistant.md`](./hr-rag-policy-assistant.md) — Fact-grounded internal policy Q&A prompt with strict citations and anti-hallucination rules.
2. [`code-review-clean-code.md`](./code-review-clean-code.md) — Clean Code, TypeScript/C#/.NET security, and maintainability review prompt.
3. [`bug-root-cause-analyzer.md`](./bug-root-cause-analyzer.md) — Structured Root Cause Analysis (RCA) prompt for production bugs and IT support escalations.
