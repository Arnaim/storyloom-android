# Milestone 1 — Storage foundation

Status: implemented on the isolated storyloom-v2 branch; verification depends on the CI result for the final commit.

## Delivered

- Pure Dart immutable scenario definitions, canonical JSON, typed world records, versioned world events and a deterministic reducer.
- Legacy adapter with explicit stable scenario IDs for the 16 unchanged bundled scenarios. Original raw content is preserved exactly; existing names anchor entity IDs in revision 1. Future scenario revisions must retain IDs when renaming entities.
- A new storyloom_v2.db, schema version 1. No v1 database access, deletion or migration. Fresh adventures only; no legacy UI integration yet.
- Scenario revisions are immutable; conflicting content under the same scenario ID/revision is rejected.
- Separate adventure/timeline identity, parent lineage, fork revision, genesis/fork checkpoint, current state and an ordered turn ledger.
- Each turn stores accepted action, narration, typed event batch, request ID and expected revision. The ledger and head update share a SQLite transaction. Exact retries return the original committed result; request-ID collisions and stale revisions are rejected. Network work must happen outside the transaction (M2/M3).
- Historical forks are non-destructive, including nested forks at earlier ancestor revisions. Replay starts at genesis and validates every fork checkpoint and applicable head. No external AI calls, real-time clock or background simulation.
- World state contains actors/locations, clock, canonical facts, directional relationship dimensions, holder-specific knowledge, owned memory records, scheduled event records and a persisted random-state field. These are storage and reducer contracts, not the M4–M8 intelligence engines.
- Scenario rating is preserved. Mature-rated scenarios require explicit adult opt-in at the new-world creation boundary; this is not a character age determination, provider override or UI age gate.

## Tests

test/v2/domain_test.dart and test/v2/timeline_repository_test.dart exercise complete seed preservation, JSON immutability, invalid schema/reference rejection, opt-in, deterministic reduction, historical replay, request idempotency, stale/concurrent writers, transaction rollback via an injected SQLite trigger, branch isolation, separate adventures, scenario version collisions, legacy path safety and 120 committed turns with database reopen.

Run:

    flutter pub get
    flutter analyze --no-fatal-infos
    flutter analyze --fatal-infos lib/v2
    flutter analyze --fatal-infos test/v2
    flutter test
    flutter build apk --debug

Milestone 0's first CI run (52225962802) resolved dependencies but failed on 11 pre-existing informational lints (Flutter Material deprecation and two legacy settings lints). CI now pins the observed Flutter 3.50.4 toolchain, reports legacy informational lints without stopping, and keeps strict analysis for both v2 source and tests. Repository-wide warnings/errors still fail. The existing content/theme/asset diff guard remains intact.

## Intentional scope limits

- No provider calls, streaming, cancellation, request recovery or narration generation yet; these belong to M2/M3. The repository accepts already validated turn data, not raw LLM proposals.
- No dynamic cast creation, autonomous goals, relationship scoring policy, semantic memory retrieval, knowledge access enforcement, faction/arc simulation, RPG progression or random-generation algorithm yet. The associated engines own those policies; do not treat stored fields as completed behavior.
- Historical replay is linear in the number of inherited turns, and state is stored as an immutable JSON projection per timeline (plus one genesis/fork snapshot). Indexed text retrieval and checkpoint acceleration/compaction should be evaluated with profiling in subsequent milestones.
- There is no user-facing v2 UI, backup/export, database encryption beyond platform file protection, side-by-side Android package, release APK or production migration. Preserve the v1 app and data. Never merge the v2 branch into main before the later release gates.
- Existing branch-level CI may be queued or running; do not claim tests passed without a completed successful result.
