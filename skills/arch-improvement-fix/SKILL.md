---
name: arch-improvement-fix
description: Use when an arch-improvement review has selected bounded findings for repair and the agent must patch only reasonable defects while preserving architecture boundaries and verification integrity.
---

# Arch Improvement Fix

## Purpose

Repair selected findings without turning the review into a cleanup spree.

## Preconditions

Before editing:

- The finding is marked `fix-now`.
- The relevant architecture context and source-of-truth docs are known.
- The change is bounded to a behavior, contract, boundary, or verification gap.
- Existing unrelated worktree changes have been identified and will not be reverted.

## Fix Flow

For every new technical failure, including verification failures, apply the technical failure evidence gate in `arch-improvement-review` before a further fix or rerun. Use upstream-first diagnosis and `superpowers:systematic-debugging` where available; record the result in the existing plan/ledger. Re-enter triage/planning if cause, scope or ownership changes. Preserve the original failure and verify the smallest real native reproduction before a full run.

1. Convert each fix-now finding into a small slice with `arch-rules-slice-planning`.
2. For behavior changes and bugfixes, use `superpowers:test-driven-development` with **Assertion Integrity (AP-076)**:
   - Write or update the smallest behavioral test that exposes the problem.
   - Assert actual state transitions, emitted events, or dependency method invocations — never synthetic receipt envelopes or fake IDs (AP-076).
   - Run it and confirm the expected failure.
   - Implement the smallest boundary-preserving fix that executes the real domain logic (no hollow stubs).
   - Rerun the targeted test.
3. For non-code fixes such as docs or config examples, define a concrete validation command or inspection check.
4. Run `arch-rules-implementation-review` on touched boundaries.
5. Run broader verification only when the change touches shared behavior or public contracts.
6. Send every skipped or deferred item to the ledger with the reason.

## Context-Preserving Remediation (Resume-Loop)

When addressing defects returned from the S9 verification gate:

- **Do NOT spawn an amnesiac subagent:** A fresh agent without context spends up to 70% of its budget re-discovering the codebase and often misinterprets the finding.
- **Resume the active implementer session:** Re-dispatch the existing implementer subagent with the structured findings packet (`path:line`, reproduction command, and reviewer draft patch if provided).
- **Reviewer Drafts / Oracle Gate:** If a reviewer proposed a candidate draft patch, the implementer evaluates and tests it. A fix is accepted only when the automated test oracle confirms the reproduction test passes without regressions.

## Reasonable Patch Standard

Patch:

- Incorrect behavior.
- Broken or ambiguous public contracts.
- Missing validation that can cause runtime failure.
- Architecture boundary violations with concrete impact.
- Missing tests around a fixed defect.
- Security, privacy, or secret-handling issues.

Do not patch by default:

- Formatting preferences already covered by tooling.
- Renames without user or architecture value.
- Optional abstractions.
- Large refactors that only make the code feel cleaner.
- Unrelated failures discovered while testing, unless they block verification; log them separately.

## Verification Evidence

Every fix must end with:

- Tests or smoke checks run.
- Architecture gates checked.
- Files changed.
- Residual risk.

If verification cannot be run, state why and log the unverified risk.
