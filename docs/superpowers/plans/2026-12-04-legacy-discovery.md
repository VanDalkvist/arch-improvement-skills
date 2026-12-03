# Bounded legacy discovery

Approved scope: add one independent optional discovery state and a narrow tool; keep the loop dependency-free with respect to analyzers. Current loop is a portable Markdown state machine, installed by skill-directory copy. Preserve S4/S5 severity/triage and S9 dual verification. No changes to target project dependencies or CI.

## Task 1 — Walking skeleton (AP-075)
- [ ] Standalone discovery skill with a read-only Knip adapter. Explicit project root, optional trusted installed executable; local project binary by default. No download, package install, config edits or autofix. Exit 0/1/2 preserves analyzer outcome; 3 = unavailable/not applicable; 64 = bad invocation. Test shell adapter with local fixture for args, working directory, missing binary and exit propagation.
- [ ] Add S3a Legacy Discovery after approved S3, before S4. Required artifact: bounded candidate packet or explicit SKIPPED/NOT_RUN; S4 owns severity and S5 triage. No analyzer details in orchestrator. Review scope max three candidates; verify real entry roots, test-only dependencies, consumers and unique invariants before proposing removal. Do not turn age/coverage into proof.
- [ ] Update README, AGENTS and installation list; existing wildcard installers already include new directory. Verify exact committed paths, transition references, frontmatter and fixture script; real Knip run only if available. Record residual gates. No mutation framework, clone detector, coverage pipeline or new ledger schema.

Plan review: small cohesive slice, independent native analyzer, explicit artifact and existing review/triage. No new mandatory dependency and no state-machine implementation coupling. Native analyzer unavailable is recorded as NOT_RUN; review can continue with bounded source evidence. Full independent dual circuit remains separate.
