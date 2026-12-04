---
name: arch-improvement-scope-filter
description: Use when selecting a bounded architecture improvement scope after findings, research and intent are established, especially before a final implementation plan or when the scope changes.
---

# Arch Improvement Scope Filter

## Purpose
Produce a bounded, evidence-based scope decision using Pareto and the ordered five-step engineering filter. The caller owns workflow transitions, authorization and artifact locations.

## Input
- Established intent and finalized Architecture Context Map.
- Severity-ranked findings and preliminary triage; actual evidence, risks and constraints.
- Authorized task scope, including whether implementation is allowed.

## Procedure
1. Pareto: identify the few changes with the strongest evidenced effect on the intended outcome, risk or recurring friction. Use qualitative evidence when no measurements exist; never impose a fixed 80/20 quota or invent scores.
2. Challenge requirements and ownership: verify the job, source, necessity and responsible boundary of each proposed requirement.
3. Delete optional steps, dependencies, abstractions and work without a demonstrated job. Retain applicable invariants, data integrity, security, actual contracts and necessary verification.
4. Simplify the remaining design and prefer the smallest coherent vertical slice.
5. Accelerate the shortest verifiable path using existing capabilities and tools.
6. Automate only justified repeated or otherwise impractical work after simplification.

Preserve severity and evidence of every finding. Scope reduction cannot make an unresolved applicable blocker pass. If the intent or constraints materially change, refresh the same context map through the caller's applicable context skill before returning a decision. Never authorize external effects or widen scope.

## Output contract: Scope Decision
Append a compact decision to the caller's existing triage artifact:
- Retained: finding IDs, selected outcomes, evidence of impact.
- Deferred / removed: IDs or proposed requirements, reasons, residual risks.
- Blocked: unresolved applicable blockers and required authority/evidence.
- Simplest path: selected approach, minimum verification, reuse; automation only if justified.
- Context: reference to finalized map and authorized scope.
- Status: READY | NO_SELECTED_FIXES | REVIEW_ONLY | BLOCKED.

For review-only work, record REVIEW_ONLY and preserve findings without authorizing execution. For missing material evidence or an unresolved applicable blocker, return BLOCKED. READY requires an authorized actionable scope and evidence-backed reasons. No new mandatory file, score, service or delivery policy. A material change to selected scope invalidates this decision; rerun the skill before replanning.

## Quick example
Three proposed improvements: prevent a duplicate external write, split a large file solely due to line count, and add a new registry for possible future integrations. Retain the duplicate-write fix with a replay test; defer cosmetic splitting and speculative registry with reasons. Reuse the current persistence boundary. Keep any independently observed critical blocker visible.
