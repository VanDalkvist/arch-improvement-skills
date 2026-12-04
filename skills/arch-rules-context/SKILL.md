---
name: arch-rules-context
description: Use when a project has an architecture/spec document and an arch-rules baseline should constrain planning, implementation, or review decisions.
---

# Arch Rules Context

## Purpose

Create a small architecture context map before planning or coding. Do not copy the whole baseline into the task; select the rules that actually govern the current project and feature.

## Use With Superpowers

- Preflight: before brainstorming, load source-owned architecture, applicable hard constraints and unresolved intent. The provisional map can contain unknowns.
- Finalize: after intent clarification and any relevant research, refresh applicability, decisions and evidence in the same map; freeze the applicable constraints before planning. For review-only work, finalize against the established review scope without inventing a design task.
- Use before `superpowers:writing-plans` or any implementation plan.
- Pair with `superpowers:test-driven-development` only after the applicable AP rules and boundaries are known.

## Catalog source and selection contract (Arch Rules 1.x)

1. Resolve the chosen baseline to a fixed source revision; for a repository use its exact Git SHA and VERSION, for a local snapshot its verified revision. Read `policy.md`, `catalog.json`, and `index.json` from the same revision. Follow any explicitly declared equivalent public contract; use the legacy complete monolith only when the project explicitly pins that historical baseline. A generated navigation-only `arch-rules.md` is never a full baseline. If a project points to that navigation path, resolve the sibling catalog at the same revision.
2. Verify catalog/schema version, index version, module ownership, complete issued ID range, reserved records and unique identities. If metadata is inconsistent or a required source/body is missing, block the dependent gate; do not fall back to stale text.
3. Inspect metadata for every active AP. Classify applicability per rule using actual surface, intent, risks and technology. Use `appliesWhen` (when present) to connect the actual engineering situation to the rule; `kind` identifies its primary knowledge type. Module, applicability, facets, kind and appliesWhen are discovery hints, not exclusion predicates. A technology preference may matter when choosing a stack; a technology practice matters when the affected technology is actually used. Preserve canonical conditions and defaults. For pinned catalogs without these fields, derive the situation from the canonical rule bodies where uncertain. Read full canonical bodies of all included or unresolved rules, including above-stage rules relevant to transitions. The stage is an obligation threshold; guidelines remain recommendations. Real data/security/external commitments must be evaluated regardless of stage. Record explicit reasons for exclusions. Resolve unknown applicability before final map approval.
4. For explicitly cited archived IDs, load the full archived text at the same revision, record status, reason and successors; never auto-substitute successors or mark an existing local obligation satisfied. If a local policy still requires an archived AP, settle the conflict/migration before planning. Reserved/unknown IDs are reported explicitly; unknown IDs block the dependent gate.
5. Context owns rule resolution. Canonical rule bodies own normative meaning, applicability conditions, priority and verification criteria; skills own the method of applying them. An AP-ID cited as an example does not create a new obligation. Planning/review consume the finalized Architecture Context Map with exact source revision and rule locators, load the required canonical bodies at that revision, and return to this skill on material scope/stage/applicability change. Reuse the same map and revision. A remote agent can read JSON and Markdown via its available file reader; local Node CLI is optional. No requirement to install a new runtime.

## Workflow

1. Read the current project architecture/spec and any project-owned policy or AGENTS.md.
2. Locate the arch-rules baseline:
   - Prefer a project-pinned copy or project policy pointer.
   - Then use a baseline URL or repository explicitly named by the user.
   - Otherwise use the default public baseline at `https://github.com/ai-meatbags/arch-rules`.
   - Apply the catalog source and selection contract above. If the selected baseline cannot be read, stop before planning or implementation. Do not invent rules or continue with generic best practices.
3. Identify the project stage: `mvp`, `prod`, or `scale`, using the owner's current policy and actual operational evidence. Stage-gated rules become mandatory at their stated threshold as defined by the canonical policy and each applicable rule. Real data/security/external obligations remain protected on any stage. If unclear, record uncertainty and the bounded assumption.
4. Build an `Architecture Context Map`:
   - Applicable critical AP rules.
   - Applicable baseline AP rules.
   - Guidelines that materially affect the design.
   - Explicitly non-applicable stack rules, such as frontend or database rules for a CLI-only project.
   - Known deviations. A deviation from `baseline` must point to a project-owned policy entry; a feature spec alone is not enough.
   - Open implementation decisions that must be settled in the plan.
5. Update the provisional map after intent/research; settle material open decisions before plan writing. If a proposed direction violates a `critical` AP rule, stop and call out the architecture conflict before planning implementation.

## Decision and evidence view

For the current task, group applicable rules by the actual engineering decisions and affected boundaries, regardless of catalog module. Maintain one applicability decision per AP-ID and one canonical source revision. Use the selected canonical bodies to derive a compact view:

- Design/context: choices to settle now, governing AP-IDs, constraints and tradeoffs.
- Planning: affected slice/contract, AP-IDs and evidence that must be designed before execution.
- Implementation: changed boundary, AP-IDs and the concrete constraints to carry into the slice.
- Review: expected evidence, affected outcome and AP-IDs needed to assess it.

A rule may appear in multiple views. These views are task-specific projections of the same context map; maturity stage, priority and applicability remain independent. Use existing project artifacts, no new mandatory document or duplicate body text. Include only decision groups that matter in the task. Keep applicable unresolved evidence obligations visible until verified or explicitly dispositioned under the project policy. Refresh affected groups when scope or applicability changes. At each phase load the canonical bodies relevant to that phase; a missing view entry never waives an applicable requirement.

Example: for a durable remote-persistence command, derive a group around atomic write, replay and subsequent delivery, and carry the chosen transactional boundary into the plan; review observed write/replay/delivery and I/O evidence. The actual applicable rules and their priority/stage come from the pinned baseline, not this example.

## Output Shape

```markdown
Architecture Context Map
- Stage: mvp | prod | scale
- Source docs: ...
- Baseline version + exact revision: ...
- Rule locators and applicability decisions: AP-ID -> status, path, reason
- Future-stage relevant rules: ...
- Archived/local references and unresolved applicability: ...
- Critical AP gates: AP-...
- Baseline AP gates: AP-...
- Not applicable: AP-... because ...
- Deviations: none | ...
- Plan decisions still open: ...
- Decision/evidence view (as relevant): design -> AP IDs and decisions; plan -> AP IDs and slice evidence; implementation -> AP IDs and affected constraints; review -> AP IDs and expected evidence
```

## Common Mistakes

- Treating `arch-rules` as a checklist to paste instead of a baseline to apply.
- Enforcing frontend, database, or server-production rules on a project that does not have that surface yet.
- Letting a feature spec override a critical AP rule.
- Starting implementation before resolving a boundary, contract, or security conflict.
