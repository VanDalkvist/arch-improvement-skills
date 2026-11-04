---
name: arch-improvement-product-review
description: Black-box synthetic user journey review for CLIs, APIs, agent tools, and UIs. Traverses real user journeys as an outside operator without inspecting internal implementation code.
---

# Arch Improvement Product Review (Black-Box Synthetic User Testing)

## Purpose

Independently verify the actual end-to-end user experience by executing real user journeys as an outside operator.

Evaluate the product as a black box: observe what the user or calling agent actually sees, experiences, and encounters, without inspecting internal implementation details.

## Core Invariant: Black-Box Isolation

```
DO NOT READ IMPLEMENTATION SOURCE CODE OR GIT DIFF DURING PRODUCT REVIEW.
INTERACT EXCLUSIVELY THROUGH COMPILED / PRODUCTION SURFACES.
```

- When conducting a product review, you are an external user, downstream consumer, or calling agent.
- Do not inspect internal files, functions, schemas, or git diffs to see how the code is structured (that is the job of unit tests and architecture review).
- **Surface Restriction:** Interact with the system **exclusively through its public compiled/packaged surfaces**:
  - For CLIs/binaries: execute compiled binaries via bash/subprocesses (`node dist/bin/...` or global CLI), NEVER importing internal TypeScript files directly.
  - For services/servers: communicate over real network sockets, HTTP endpoints, or stdio streams.
  - For libraries/SDKs: consume strictly through public exported package entry points (`package.json#exports`), never reaching into internal `src/` modules.

## When To Use

- In state S9 of `arch-improvement-loop` as the product verification circuit alongside `arch-rules-implementation-review`.
- When evaluating any feature, bugfix, or refactor to verify that the end-to-end user or operator experience remains intact, coherent, and free of regressions.
- When an implementation passes unit tests but needs verification against actual user expectations, CLI/UI ergonomics, and edge states.

## The Three Golden Journeys (Execution Matrix)

Actively execute real commands or interactions across three mandatory journeys:

### 1. Happy Path (Primary Value Journey — Functional Outcome Invariant)
- Execute the primary intended user flow with realistic, valid inputs.
- **Functional Outcome Invariant (Anti-Receipt Rule):**
  - An acknowledgment receipt (e.g. an acceptance token, task ID ticket, HTTP 202 response, or "task queued" banner) **IS NOT A FINISHED HAPPY PATH**.
  - The journey is complete ONLY when the actual functional deliverable is observed: response streamed/printed, file created, database record persisted, or task outcome verified.
  - Returning an acknowledgment receipt while the underlying operation was never executed or fails silently is classified as **[P1] False Success / Hollow Acknowledgment (AP-076)**.
- **Verification checks:**
  - Did the command/flow complete successfully with exit code 0?
  - Is the delivered outcome complete, clear, and directly usable?
  - Does the output avoid cognitive noise, internal stack traces, or developer jargon?
  - Is progress feedback provided if the operation takes noticeable time?

### 2. Cold-Start / Empty State (Zero-Data Journey)
- Trigger the command or view in a fresh environment, with no prior records, an empty query, or missing data.
- **Verification checks:**
  - Does the system show a helpful, legible empty state (e.g. "No items found. Run `...` to create one")?
  - Does it avoid crashing, throwing raw runtime errors, or exiting with silent blankness?

### 3. Error Recovery & Edge Case (Adversarial Operator Journey)
- Pass invalid arguments, malformed options, nonexistent paths/IDs, or trigger an abort (Ctrl-C/cancellation).
- **Verification checks:**
  - Does the failure surface an actionable error message explaining **what went wrong** and **what the user can do next**?
  - Are internal exceptions or raw stack traces shielded from the user?
  - Does failure or cancellation leave background processes, locks, or dirty files hanging?

## Severity Classification (User-Impact Focused)

- **P0 (Catastrophic / Blocker):**
  - Data loss, corruption, or irreversible destructive action without explicit user confirmation.
  - Process hangs indefinitely or enters an infinite loop without exiting.
  - False success: reporting success while the operation silently failed or dropped user data.
- **P1 (Critical Journey Failure):**
  - Primary happy path is broken or impossible to complete.
  - Command crashes with an unhandled runtime error or exits silently with zero feedback.
  - Inability to recover from a common user mistake without manual database/file intervention.
- **P2 (Degraded Experience / Unhandled State):**
  - Unhelpful error message that dumps a raw stack trace or internal error code without next-step guidance.
  - Blank output or silent exit on empty data without explaining what happened.
  - Long-running operation with zero feedback, leaving the user unsure if the system is hung.
  - Broken CLI contract (wrong exit code, unformatted output blob).
- **P3 (Cosmetic / Minor Polish):**
  - Minor phrasing, typos, formatting, alignment, or non-blocking ergonomic suggestions.

## Canonical Output Format

```markdown
# Продуктовое ревью [S9b: Product Verify Gate]

## 1. Executed User Journeys
1. **Happy Path:** `<command or action>` -> `<outcome: PASS / FAIL / issues>`
2. **Empty / Cold-Start:** `<command or action>` -> `<outcome: PASS / FAIL / issues>`
3. **Error Recovery:** `<command or action>` -> `<outcome: PASS / FAIL / issues>`

## 2. Findings
- [P1/P2/P3] <title>
  - Journey: Happy Path | Empty State | Error Recovery
  - Action: <exact command or input supplied>
  - Expectation: <what a user or calling agent legitimately expects>
  - Reality: <what the system actually printed or did>
  - Fix decision: fix-now | log-only | blocked

(If no defects are found, state: "Findings: - None")

## 3. Product Verification
- Primary Journey Complete: YES | NO
- Feedback & Error Clarity: YES | NO
- Clean State & Clean Exit: YES | NO
- Residual User Risk: ...

## Итоговый вердикт
VERDICT: PASS | FAIL
```

## Verdict Rules

- **VERDICT: FAIL** if:
  - Any unresolved P0, P1, or P2 findings exist (P0, P1, and P2 are all blocking defects that fail the review gate).
  - The primary happy path failed to complete.
  - Silent failure or false success is detected.
- **VERDICT: PASS** only when:
  - All target journeys were tested through real execution.
  - The primary happy path succeeds completely.
  - No open P0, P1, or P2 findings exist.
  - Only P3 findings (minor polish or cosmetic suggestions) remain triaged as `log-only`.

## Common Mistakes

- Inspecting code or git diff instead of executing black-box commands.
- Substituting unit test results for real user interaction.
- Excusing raw stack traces or silent exits as "expected internal errors".
- Testing only the happy path while ignoring empty states and invalid arguments.
