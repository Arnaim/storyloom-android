# Milestone 3 — Story turn orchestration

Status: implemented on storyloom-v2; automated verification required on the final commit. Device and live provider testing deferred to the integration/beta stages.

## Delivered

- Typed player actions: opening, speech, free-form action, continue, explicit wait, explicit move. Turn ledger preserves structured action metadata while continuing to read M1 turns without it.
- Persistent turn request journal (v2 SQLite schema 2). Version 1 upgrades transactionally without replacing the database. No v1 app data migration or deletion.
- Stable request ID, immutable intent (including provider profile metadata but no credential), source revision, optional alternate timeline, status and attempt counter. Pending ownership is enforced in SQLite across orchestrator instances. Failed/cancelled/interrupted requests require explicit retry; already committed intents return the stored result without any provider call. Conflicting content for the same request ID is rejected.
- Single shared transaction for accepted narration, typed event batch, canonical projection, request status and (for a rewrite) new timeline creation. No network work while a write transaction is held.
- Cancellation checks before network work, during streaming, before transaction writes and at the last transaction guard. If cancellation arrives after the final guard/commit has begun, the committed result wins. A draft never becomes a successful response on its own. No hidden quota consumption on restart.
- Startup recovery marks abandoned pending requests interrupted. No automatic resubmission. New attempts are fenced by their attempt number so an old process cannot finalize a newer attempt. The composition root assumes one exclusive main-isolate owner; UI integration is later.
- Non-destructive regeneration and historical editing. A rewrite reads the revision preceding the replaced action, with the original action metadata or explicitly edited action. The alternative branch is published only with a successful replacement. Failed/cancelled edits do not create empty branches or remove old narration.
- A small local action planner and pure state reducer validate clock and explicit movement. Opening advances zero minutes; speech one minute; action/continue/move five minutes; explicit wait uses the selected duration (1–1440 minutes). This is a provisional deterministic policy, not the M7 scheduler or travel simulation.
- Bounded prompt assembly: scenario rules, explicit player action, current/planned location and time, cast IDs, recent accepted turns, player observations, selected character descriptions, optional scenario background. The prompt preserves the player action, does not send the raw world state, and excludes persisted private NPC knowledge/memories. If mandatory context exceeds budget, generation fails before network. Scenario descriptions may still contain narrative secrets; full actor-specific access control is M5.
- Default one narration request, optional second request to extract up to three literal evidence-backed observations. JSON-mode output or strict JSON text parsing depending on model capability. Only a narrow allowlisted schema is accepted. Observations are stored as player-scoped claims with confidence 60, never as objective canonical facts. Arbitrary LLM state patches, invented evidence and unknown fields are rejected. If opted-in extraction fails, the entire turn is uncommitted; no silent fallback.
- Draft/completion protocol checks: require exactly one final result, non-empty output and matching streamed text. All drafts are transient; failures are recorded as safe diagnostic codes. Provider usage is exposed on the fresh result, not persisted as a usage ledger yet.

## Flow

Stage request -> resolve exact source revision -> plan and validate local action -> assemble bounded context -> stream draft -> optionally extract observations -> validate reducer -> atomically finalize -> return committed outcome.

The user-visible UI must distinguish pending, failed, interrupted, cancelled and committed. Cancellation may already have incurred provider quota. The production runtime can cancel and settle active requests before database closure. It is not wired into v1 UI.

## Verification

M2's last CI failed before tests on nullable transport-response analysis and strict lint issues. This milestone corrects those errors without weakening the analysis gates. The prior Android plugin patch remains on the v2 branch. All current tests are configured to run in GitHub Actions.

test/v2/turn_orchestrator_test.dart contains 18 regression tests for typed actions and time, draft isolation, request idempotency, stream failure, explicit retries, cancellation, missing/mismatched completion, preflight rejection, concurrent ownership, crash recovery/fencing, regeneration, historical editing, cancellation inside the SQL transaction, injected SQL rollback, valid/invalid extraction, private NPC data omission, graceful shutdown and v2 schema 1 migration. The gateway is scripted; storage is real SQLite FFI. No live API keys are needed.

Commands:
    flutter analyze --fatal-infos lib/v2
    flutter analyze --fatal-infos test/v2
    flutter test test/v2
    flutter test
    flutter build apk --debug

## Remaining limits

- M4 supplies indexed long-term memory and context retrieval; M5 supplies character knowledge isolation and semantic world/character consistency; M6–M8 implement relationship changes, autonomous simulation and narrative direction. M3 cannot mechanically guarantee a prose response never contradicts a scenario, reveals a secret, or violates player agency; prompt constraints and structured evidence validation are not semantic verification.
- No AI-generated arbitrary canonical updates, hidden provider fallback, background progression, provider-policy bypass or mandatory paid calls.
- Historical replay currently scans the ledger and reads recent turns from full history. Profiling, bounded queries, checkpoints and durable usage accounting are later work.
- Existing prebuilt stories, art, themes and stable main remain unchanged; only the v2 branch is affected. No APK release and no merge. Main testing/live model checks are deferred as requested, but passing automated CI must be observed before calling M3 verified.
