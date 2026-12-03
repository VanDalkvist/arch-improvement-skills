---
name: arch-improvement-legacy-discovery
description: Discover a bounded set of dead production paths, unused dependencies and retired contracts before review. Use for legacy cleanup, migrations, and architecture simplification.
---

# Legacy Discovery

## Purpose

Find high-leverage deletion candidates within the approved scope. This is a read-only discovery tool. S4 review assigns severity and S5 triage decides what to plan; this skill never changes code or tests.

## Inputs and budget

Use S2 Architecture Context Map and S3 approved scope at the current revision. One bounded pass, at most three actionable candidates per cycle. For a greenfield or unrelated task with no cleanup signal, emit SKIPPED and proceed. Do not broaden the scope.

## Discovery

1. Trace production entrypoints and their owners; compare production references with test-only references and dependencies. Include manifests, package exports, scripts, CI, dynamic loading, external consumers and historical persisted formats. An exported API is an entrypoint until its actual consumer contract has been checked.
2. For a trusted JS/TS checkout with an approved, already installed Knip binary, use the standalone `scripts/scan.sh ROOT [ABSOLUTE_KNIP_PATH]` in this skill. The default is ROOT/node_modules/.bin/knip. Record version, revision, entry roots and exit status. It calls native Knip production mode with JSON output. Codes 0/1 = analysis completed (1 = findings); 2 = analyzer failure; 3 = unavailable/not applicable; 64 = invalid invocation. On absence or failure record NOT_RUN/NOT_VERIFIED and use only source evidence that is actually available. No install, network fetch, config mutation, autofix or mandatory analyzer dependency. Run only approved project tooling/configuration, which may execute code.
3. Select up to three candidates by impact: entire retired implementation, unnecessary production or test dependency crossing ownership, or unused public surface with confirmed consumer inventory. Use source references and product paths to corroborate; test-only references can indicate either dead code or legitimate boundary tests. Keep unique invariants and move integration checks to the composition owner when needed. For other stacks use their already available native analysis only when appropriate. Age, low coverage and textual similarity alone cannot justify deletion.

## Artifact to S4

Append a compact subsection to the existing cycle review artifact: revision/scope, analyzer status and command, then candidate (file/symbol/dependency), evidence of reachability and consumers, product impact, retained contract/test owner and smallest verification. Mark unknown consumers or data disposition as unresolved. Output up to three candidates, NONE (when scoped evidence supports it), SKIPPED or NOT_RUN. Do not create a separate permanent report schema or acceptance gate.

S4/S5 own all decisions. Existing S6/S8/S9 plan, execution and verification rules apply. No automatic deletion, historical data cleanup or new analyzer infrastructure. Clone detection, coverage and mutation testing remain optional focused investigations outside this routine step.

References: https://knip.dev/features/production-mode and https://knip.dev/explanations/entry-files and https://knip.dev/reference/cli .
