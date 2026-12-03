---
name: arch-improvement-review
description: Use when reviewing an existing codebase for an arch-improvement cycle where findings must be severity-ranked, architecture-aware, product-aware, and separated from style-only observations.
---

# Arch Improvement Review

## Purpose

Find defects worth acting on. Lead with impact, not taste.

## Review Scope

Review against:

- Product/user journey failures.
- Correctness and data integrity.
- Security, secrets, privacy, and unsafe side effects.
- Public contracts: APIs, CLIs, schemas, events, files, provider DTOs.
- Architecture gates from the current Architecture Context Map.
- Error handling, config validation, observability, and operability.
- Tests that are missing around changed or risky behavior.

## Technical failure evidence gate

For each technical failure, establish the cause before recommending a repair. Use `superpowers:systematic-debugging` where available, following project policy. In dependency/integration failures resolve the actual version, platform and provider; search public upstream documentation, issue trackers/discussions, release notes and pinned source/tests for the exact sanitized symptom. Apply any project rule requiring this search for every failure. Record source URLs, observed evidence, a root-cause hypothesis and the smallest discriminating reproduction in the existing finding/plan/ledger. If search or the runtime is unavailable, state that limitation and distinguish verified local evidence from hypotheses. Protect secrets/private payloads in search and repros.

Prefer the supported native path; demonstrate a missing capability before proposing an adapter, wrapper or fallback. Use the appropriate upstream skill/reference for the affected technology. Keep domain and integration ownership explicit. Contain urgent harm first; do not repeat uncertain side effects. Return evidence to S5/S6 before broadening scope.

## Resource regression evidence gate

For Vanya Arc Cloudflare D1 changes or live operations, retrieve and apply [D1-Q01 — shared quota policy](https://github.com/VanDalkvist/cloudflare-deploy/blob/main/docs/d1-quota-policy.md) before the economic evidence gate and before any bounded provider probe. Use its current account headroom, reserve and stop rules, including all prerequisites and concurrent workloads. Keep project-neutral review rules unchanged.

Trigger this gate for changes to metered I/O, SQL/query plans, indexes, schemas, triggers/views, serialization, batch admission, retries or a caller's workload shape. A prior cost receipt becomes historical evidence for the affected changed path.

- Identify the useful unit of work and all prerequisites, including cold start, first publication, resumed and no-op/replayed work; a small result limit may admit a large prerequisite. Estimate the full effect before running it.
- On the exact schema and production-representative skew/scale, verify semantic equivalence, inspect query plans and measure work at two or more cardinalities when scaling is at risk. Add a narrowly scoped regression that catches the observed failure. Include triggers and nested operations; avoid treating a green correctness suite or faster elapsed time as cost proof.
- Define the expected provider metrics and an operation budget before cloud execution. Use provider Insights/observability to diagnose existing usage without replaying expensive requests. Run one bounded probe only when local evidence and the remaining account budget justify it. Record actual rows/requests/bytes/tokens as appropriate, then scale deliberately. A response-based cap is a soft stop; an in-flight operation and other clients can exceed it. Stop subsequent effects on exceeded budget, quota, missing cost evidence or ambiguous outcome; preserve durable state and reconcile.
- Check native dependency/configuration preflight before costly capture. Preserve source-owned safe diagnostic codes (including digits), stage, provider status/category and reconciliation state through public CLI/API boundaries. Exercise the actual error propagation.
- Record exact revision, scope and residual evidence gaps. Mark missing cost or native verification as NOT_RUN/NOT_VERIFIED; do not infer current success from a historical test count. Use targeted checks, no blanket acceptance loop or speculative shared infrastructure.

Learning source: [Ferma INC-D1-002 postmortem](https://github.com/VanDalkvist/ferma/blob/main/docs/arch-improvement/2026-12-03-inc-d1-002-learning.md). For Cloudflare consult [resource economy](https://github.com/VanDalkvist/cloudflare-deploy/blob/main/docs/resource-economy.md).

## Finding Format

```markdown
- [P1] <title>
  - Evidence: <file:line, command, failing test, or contract>
  - Impact: <user/product/architecture/runtime consequence>
  - Rule: <AP-ID or project rule, if applicable>
  - Fix decision: fix-now | log-only | blocked
```

Severity:

- P0: data loss, credential leak, destructive side effect, impossible core journey, severe security issue.
- P1: broken core behavior, public contract regression, critical architecture boundary violation.
- P2: real defect with bounded blast radius or missing verification around risky behavior.
- P3: maintainability issue, confusing structure, weak naming, style, or optional cleanup.

## Fix Decision Rules

Fix now when the finding is P0-P2, the repair is bounded, and verification is available.

Log only when the issue is style, broad refactor, speculative design, unclear value, or too large for the current cycle.

Block when the fix needs product approval, architecture change, secret handling, data migration, external side effects, or destructive operations.

## Verdict Rules

When evaluating an implementation slice or reviewing code:

- **VERDICT: FAIL** if:
  - Any unresolved P0, P1, or P2 findings exist (P0, P1, and P2 are all blocking defects that fail the gate).
  - Architecture boundaries or public contracts are violated.
  - Verification evidence is missing or inconclusive.
- **VERDICT: PASS** only when:
  - No open P0, P1, or P2 findings exist.
  - All selected fixes have verifiable evidence.
  - Only P3 findings (style, optional cleanup, minor maintainability observations) remain triaged as `log-only`.

## Guardrails

- Do not report style as a bug unless it creates a real maintenance or user risk.
- Do not accept passing tests as proof of architecture compliance.
- Do not recommend a rewrite when a boundary-preserving slice would solve the defect.
- Do not hide assumptions. If evidence is missing, say so in the finding.
