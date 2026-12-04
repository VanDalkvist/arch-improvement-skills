---
name: arch-rules-slice-planning
description: Use when turning an architecture document and arch-rules context map into an implementation plan or task breakdown.
---

# Arch Rules Slice Planning

## Purpose

Convert architecture intent into implementation slices that preserve boundaries. Plan by behavior and architecture boundary, not by incidental file lists.

## Use With Superpowers

- Use after `arch-rules-context`.
- Use alongside `superpowers:writing-plans`.
- Each implementation slice should be executed with `superpowers:test-driven-development` unless the user explicitly excludes TDD.

## Catalog consumption

Use the finalized Architecture Context Map from `arch-rules-context`, including baseline version/revision, applicability decisions and rule locators. Read selected canonical rule bodies and verification criteria at that exact revision. Return to `arch-rules-context` on material scope/stage change or unresolved reference; never infer rules from numeric ranges, titles or tags. For archived explicit references follow the context skill's status/migration contract. A generated index is discovery metadata; requirements live in canonical bodies.

## Decision-driven planning

Use the context map's decision/evidence view if present. Group the applicable canonical rules by the slice's real choices and boundaries, even when their catalog modules differ. Carry design constraints and expected review evidence into the saved plan; identify evidence required before implementation. Where an applicable rule has no assigned decision or evidence group, resolve its role with the context skill. Keep phase views compact and reference AP IDs rather than repeat rule bodies. Do not use phase membership to exclude a requirement.

## Planning Method

1. Use the finalized context map to identify the changed capabilities, boundaries, risks and applicable canonical rules. Translate each material rule into a concrete design decision and a check of the relevant behavior. Cite the rule ID and source revision; obtain requirement details from its canonical body.
2. Plan coherent vertical increments around observable behavior. For an architectural boundary or migration, identify the smallest complete representative path and the evidence needed to validate it. Apply the selected baseline's requirements for sequencing and completeness (for example AP-075 in the default catalog, when applicable).
3. For each slice identify the owning capability, public contract, affected dependencies and acceptance evidence. Keep implementation decisions and necessary signatures in the plan; omit full code transcripts.
4. Define the test or documented non-code check that demonstrates the intended result. Choose evidence appropriate to the actual behavior: returned value, state transition, integration effect or dependency call. Evaluate it against the applicable verification rules (for example AP-076 in the default catalog, when applicable).
5. Include applicable input, security, data and operational constraints in the slice that changes their boundary. For persistence work, derive relevant atomicity and I/O checks from the selected rules.
6. Resolve material architecture conflicts with the context skill before approving the plan. If scope changes, refresh the context map. A planning example or AP reference never activates a rule independently of that map.

## Slice Template

```markdown
### Slice N: <behavior / vertical capability>
- Boundary: <layer/component>
- AP gates: AP-... (decision/constraint and intended evidence for this slice)
- Evidence before change: <behavioral red test or concrete non-code inspection>
- Implementation: <smallest complete path satisfying applicable gates>
- Verification: <observable outcome and evidence required by selected rules>
- Stop condition: <critical AP or contract violation>
```

## Common Mistakes

- Deferring validation of an affected end-to-end boundary until after extensive isolated work.
- Planning one task per future file before the architecture boundary is clear.
- Writing full code transcripts in the plan instead of architectural decisions and contract specifications.
- Allowing tests that only verify return receipts while mocking out all actual execution paths.
- Hiding cross-layer coupling inside "service" or "helper" tasks.
- Deferring input validation, typed errors, or DTO mapping to a vague cleanup step.
- Treating adapters as owners of business rules instead of implementation details behind ports.
