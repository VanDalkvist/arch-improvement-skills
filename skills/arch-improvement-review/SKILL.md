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

For changes affecting resource consumption, apply the relevant architecture rules from the Architecture Context Map and the target project's operating contract. Require fresh, risk-proportionate evidence for the changed path before accepting a fix or scaling expensive operations. Record observed costs, verification scope and unresolved evidence gaps in the existing finding or ledger. Preserve the established failure and reconciliation contracts.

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
