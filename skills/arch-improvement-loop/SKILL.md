---
name: arch-improvement-loop
description: "Use when asked to repeatedly review and improve an existing codebase, especially when the work must combine Superpowers, architecture rules, feedback, fixes, and durable markdown logging. Триггеры: «придумай как сделать», «арх ревью», «архитектурное ревью», «арх луп», «почини через арх луп», «рефакторинг», «сделай фичу», «добавь сервис», «создай модуль», «анализ кодовой базы»."
---

# Arch Improvement Loop

## Purpose

Run a bounded review -> fix -> verify -> learn cycle for any repository. This is a thin orchestrator; delegate real work to the narrower skills below instead of expanding this skill into a god-skill.

## Runtime Contract

This skill is a state machine over Superpowers plans. Do not treat the cycle as an informal checklist.

Hard rules:

- No code edits before a written Superpowers plan exists for the selected fixes.
- No plan before memory, orientation, and architecture context are loaded.
- No fix execution outside the plan, except to unblock a verification command; log the exception.
- No state transition without producing that state's required artifact.
- The orchestrator only routes states. Narrow skills do the work.
- Technical failures in S4/S8/S9 route through `arch-improvement-review`'s evidence gate; use `arch-improvement-fix` for bounded remediation, re-enter triage/planning when scope changes, and retain source-linked evidence in existing artifacts. No new cycle state.

## State Machine

| State | Required skills | Required artifact | Allowed next states |
| --- | --- | --- | --- |
| S0 Bootstrap | `superpowers:using-superpowers`, local project instructions | Repo root, branch, dirty worktree notes | S1 |
| S1 Memory Load | `arch-improvement-memory` | Active memory lessons or `none` | S2 |
| S2 Orientation | `arch-improvement-orientation`, `arch-rules-context` | Architecture Context Map | S3 |
| S3 Brainstorm | `superpowers:brainstorming` | Approved design from user (hard-gate) | S3a |
| S3a Legacy Discovery | `arch-improvement-legacy-discovery` | Bounded candidate packet or explicit SKIPPED/NOT_RUN | S4 |
| S4 Review | `arch-improvement-review`, `arch-rules-implementation-review` | Severity-ranked findings | S5 |
| S5 Triage Gate | `arch-improvement-review`, `arch-improvement-ledger` | `fix-now`, `log-only`, `blocked` decisions | S6 if fix-now exists; S10 if none |
| S6 Plan Write | `superpowers:writing-plans`, `arch-rules-slice-planning` | Saved Superpowers plan with checkbox steps | S7 |
| S7 Plan Review | `arch-rules-slice-planning`, `superpowers:writing-plans` | Critical review of the plan before execution | S8 if plan is sound; S6 if plan has gaps; S11 if blocked |
| S8 Execute Fix Slice | `arch-improvement-fix`, `superpowers:test-driven-development` | Red/green evidence or documented non-code validation | S9 per slice; S8 for next slice |
| S9 Verify Gate | `superpowers:verification-before-completion`, `arch-rules-implementation-review`, `arch-improvement-product-review` | Fresh verification evidence (dual-circuit PASS) | S10 if all selected fixes verified; S8 if a planned slice remains; S11 if blocked |
| S10 Ledger Update | `arch-improvement-ledger` | Cycle section in markdown ledger | S11 |
| S11 Learn Gate | `arch-improvement-memory` | New memory entry or explicit `no durable lesson` | S1 for another cycle; S12 to stop |
| S12 Stop | `arch-improvement-ledger` | Final summary with ledger path | terminal |

## Planning Rules

In S6, delegate plan creation to `superpowers:writing-plans` and `arch-rules-slice-planning`. Save it to the Superpowers plan location unless local instructions override it:

```text
docs/superpowers/plans/YYYY-MM-DD-arch-improvement-cycle-N.md
```

The plan artifact must strictly satisfy the contracts defined in `arch-rules-slice-planning`:
- **Slice 0 Invariant (AP-075):** If the cycle introduces a new subsystem, architectural boundary, multi-package layout, or protocol migration, Task 1 must be Slice 0 (Walking Skeleton) — a minimal, end-to-end vertical slice proving the pipeline before horizontal layering.
- **Lean Plan Format:** Decisions, interfaces, signatures, spec values, and test assertions (no whole-code transcripts).
- **Behavioral Assertions (AP-076):** Failing tests must assert actual state changes or dependency calls, not empty receipt envelopes.
- Bounded fix slices covering `fix-now` findings, explicit exclusions for `log-only`/`blocked`, and ledger/memory update steps.

Do not execute S8 until S7 has critically reviewed the saved plan.

## Execution Rules

In S7/S8, delegate execution to `arch-improvement-fix` (supported by `superpowers:executing-plans` or `superpowers:subagent-driven-development`).

The executor must strictly follow the execution standards in `arch-improvement-fix`:
- Execute only planned fix slices.
- Follow TDD with **Assertion Integrity (AP-076)**: test assertions must verify actual execution and state changes, rejecting vacuous stubs.
- **Context-Preserving Remediation (Resume-Loop):** When resolving review findings, re-dispatch the existing implementer subagent with the structured findings packet to preserve accumulated working context.
- Style-only issues remain `log-only`.

### Two-Circuit Parallel Verification (S9)

In state S9 (Verify Gate), the orchestrator launches two parallel independent verification circuits:

1. **Architectural Reviewer:** Dispatched with `arch-rules-implementation-review` (evaluates architecture boundaries, AP rules, and the 4 Semantic Probes: Dependency Traceability, Runtime Completeness, Entry Point Wiring, and Anti-Gaming).
2. **Product Reviewer:** Dispatched with `arch-improvement-product-review` (evaluates real user journeys as a true black box on compiled surfaces, enforcing the Functional Outcome Invariant against hollow acknowledgment envelopes).

The S9 gate is passed ONLY when BOTH reviewers produce their required verification artifacts with `VERDICT: PASS`. If either reviewer reports `FAIL`:
- Findings are triaged (`fix-now`, `log-only`, `blocked`).
- Unresolved P0/P1/P2 issues return to S8 (or trigger a plan revision in S6). Any open P0, P1, or P2 finding triggers `VERDICT: FAIL` in the review gate.
- Advancing to S10 (Ledger Update) is blocked until both circuits pass or the failure is explicitly marked `blocked` with user approval.

### Orchestrator Diff Gate (Pre-S10 Invariant)

Before merging a completed branch or advancing from S9 to S10, the lead orchestrator MUST NOT passively rubber-stamp subagent completion markdown ("Postbox Syndrome"):
- The orchestrator MUST run `git diff origin/main..HEAD --stat` and inspect the core implementation files.
- The orchestrator MUST verify with its own eyes that implementations are genuine, dependencies are wired, and no fake ID generators or empty stubs were committed.
- Only after diff verification does the orchestrator merge the branch and advance to S10.

## Triage Gate (S5)

In S5, classify every finding from S4 using the fix decision rules defined in `arch-improvement-review`:
- `fix-now`: Bounded P0/P1/P2 defects with an available verification path -> advance to S6.
- `log-only`: Style, optional cleanup, or low-value refactors -> record in ledger and exclude from plan.
- `blocked`: Changes needing product approval, secret handling, or migrations -> halt or escalate.

If no `fix-now` findings remain, transition directly from S5 to S10 (Ledger Update).

## Stop Conditions

Stop the current cycle when:

- No remaining fix-now items are bounded enough to repair safely.
- Verification fails for reasons outside the selected slice.
- The next change would require product or architecture approval.
- A critical architecture rule conflicts with the proposed direction.

## Output

Report the current cycle number, fixed items, logged-only items, verification evidence, and the path to the markdown ledger. Keep the answer short; the ledger holds the detail.
