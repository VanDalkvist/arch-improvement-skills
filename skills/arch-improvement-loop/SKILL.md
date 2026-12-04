---
name: arch-improvement-loop
description: "Use when asked to repeatedly review and improve an existing codebase, especially when the work must combine Superpowers, architecture rules, feedback, fixes, and durable markdown logging. Триггеры: «придумай как сделать», «арх ревью», «архитектурное ревью», «арх луп», «почини через арх луп», «рефакторинг», «сделай фичу», «добавь сервис», «создай модуль», «анализ кодовой базы»."
---

# Arch Improvement Loop

Workflow contract: 1.0.0. Version source: repository `VERSION`.

## Purpose

Run a bounded review -> fix -> verify -> learn cycle for any repository. This is a thin orchestrator; delegate real work to the narrower skills below instead of expanding this skill into a god-skill.

## Runtime Contract

This skill is a state machine over Superpowers plans. Do not treat the cycle as an informal checklist.

Hard rules:

- No code edits before a written Superpowers plan exists for the selected fixes.
- No plan before memory, orientation, and architecture context are loaded.
- No fix execution outside the plan, except to unblock a verification command; log the exception.
- No state transition without producing that state's required artifact.
- Repository integration, version-control strategy, release, and activation belong to the target project's operating contract. This loop supplies scoped verification evidence and does not prescribe delivery mechanics.
- Use an explicitly authorized scope. Clarify material ambiguity; request approval only when the applicable operating contract or authorization requires it. For a settled task, record the existing intent.
- The orchestrator only routes states. Narrow skills do the work.
- Technical failures in S4/S8/S9 route through `arch-improvement-review`'s evidence gate; use `arch-improvement-fix` for bounded remediation, re-enter triage/planning when scope changes, and retain source-linked evidence in existing artifacts. No new cycle state.

## State Machine

| State | Required skills | Required artifact | Allowed next states |
| --- | --- | --- | --- |
| S0 Bootstrap | `superpowers:using-superpowers`, local project instructions | Target root, source revision and existing changes | S1 |
| S1 Memory Load | `arch-improvement-memory` | Active memory lessons or `none` | S2 |
| S2 Orientation | `arch-improvement-orientation`, `arch-rules-context` | Provisional Architecture Context Map with hard constraints | S3 |
| S3 Intent & Research | `superpowers:brainstorming` when applicable, relevant research, `arch-rules-context` | Established intent and finalized Architecture Context Map; approval only when required by applicable policy | S3a |
| S3a Legacy Discovery | `arch-improvement-legacy-discovery` | Bounded candidate packet or explicit SKIPPED/NOT_RUN | S4 |
| S4 Review | `arch-improvement-review`, `arch-rules-implementation-review` | Severity-ranked findings | S5 |
| S5 Triage & Scope Filter | `arch-improvement-review`, `arch-improvement-ledger` | `fix-now`, `log-only`, `blocked` decisions; Pareto and five-step scope reduction | S6 if authorized fix-now exists; S10 for review-only or no selected fixes |
| S6 Plan Write | `superpowers:writing-plans`, `arch-rules-slice-planning` | Saved Superpowers plan with checkbox steps | S7 |
| S7 Plan Review | `arch-rules-slice-planning`, `superpowers:writing-plans` | Critical review of the plan before execution | S8 if plan is sound; S6 if plan has gaps; S11 if blocked |
| S8 Execute Fix Slice | `arch-improvement-fix`, `superpowers:test-driven-development` | Red/green evidence or documented non-code validation | S9 per slice; S8 for next slice |
| S9 Verify Gate | `superpowers:verification-before-completion`, `arch-rules-implementation-review`, `arch-improvement-product-review` | Fresh verification evidence (dual-circuit PASS) | S10 if all selected fixes verified; S8 if a planned slice remains; S11 if blocked |
| S10 Ledger Update | `arch-improvement-ledger` | Cycle section in markdown ledger | S11 |
| S11 Learn Gate | `arch-improvement-memory` | New memory entry or explicit `no durable lesson` | S1 for another cycle; S12 to stop |
| S12 Stop | `arch-improvement-ledger` | Final summary with ledger path | terminal |

## Context and Planning Rules

S2 loads constraints before design. S3 settles intent and research, then finalizes the same context map before review/planning. For an already established review-only task, record the review scope and finalize the map directly. Use the applicable clarification workflow or project-authorized equivalent; do not add an approval requirement solely because a generic template contains one. If the selected workflow requires approval beyond available authorization, stop or use a permitted equivalent.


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

### Orchestrator Evidence Gate (Pre-S10 Invariant)

Before advancing from S9 to S10, the lead orchestrator must independently inspect the actual change set against the recorded starting source revision and scoped paths, accounting for concurrent work. Inspect the core implementation, actual dependency wiring and real execution evidence; reject fake IDs, empty stubs and unsupported completion claims. Follow the target project's delivery policy separately. If evidence is missing, record the exact gap and do not claim independent acceptance.

## Triage Gate (S5)

In S5, classify every finding from S4 using the fix decision rules defined in `arch-improvement-review`:
- `fix-now`: Bounded P0/P1/P2 defects with an available verification path -> advance to S6.
- `log-only`: Style, optional cleanup, or low-value refactors -> record in ledger and exclude from plan.
- `blocked`: Changes needing product approval, secret handling, or migrations -> halt or escalate.

Before S6, challenge the proposed scope using Pareto and the five-step engineering filter:
1. Pareto: identify the few changes with the strongest observed impact on the actual outcome, risk or repeated friction. No fixed 80/20 quota or fabricated scoring.
2. Challenge requirements and ownership: verify each requirement and its source.
3. Delete optional steps, dependencies and proposed abstractions that lack a demonstrated job.
4. Simplify the remaining design.
5. Accelerate the shortest verifiable path.
6. Automate only justified repeated or otherwise impractical work after simplification.

Keep this as a compact decision in the existing triage artifact. Preserve applicable critical invariants, safety, data integrity, real contracts and necessary verification. Open defects retain their severity and explicit disposition; scope reduction cannot turn an unresolved applicable blocker into PASS. If requirements change, refresh the same Architecture Context Map before planning. Review-only scope exits to S10 with findings, without executing fixes; if no authorized `fix-now` findings remain, transition directly to S10.

## Stop Conditions

Stop the current cycle when:

- No remaining fix-now items are bounded enough to repair safely.
- Verification fails for reasons outside the selected slice.
- The next change would require product or architecture approval.
- A critical architecture rule conflicts with the proposed direction.

## Output

Report the current cycle number, fixed items, logged-only items, verification evidence, and the path to the markdown ledger. Keep the answer short; the ledger holds the detail.
