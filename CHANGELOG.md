# Changelog

## 2.0.0 — 2026-12-04

- Extract S5 scope filtering into independent `arch-improvement-scope-filter` skill; mandatory dispatch with explicit Scope Decision.
- S6 requires READY; scope changes return to S5. Missing dependency or decision blocks planning.
- Breaking installation contract: install all nine skills together. Preserve project-owned delivery and existing verification gates.


## 1.0.0 — 2026-12-04

First explicit major workflow version; previous repository revisions had no tracked version metadata. SemVer applies to the portable state machine contract: MAJOR incompatible state/required artifact changes, MINOR compatible capability additions, PATCH compatible corrections. Update VERSION, README version and changelog together.

- Delivery and version-control policy belongs to the target project.
- Two-phase architecture context: preflight before intent/research, final map afterward.
- S5 includes Pareto and ordered five-step scope reduction before planning; review-only exit.
- Evidence gate checks actual change set and wiring using the recorded source revision.
- Preserves independent architecture/product verification, critical invariants, and explicit blocked status.
