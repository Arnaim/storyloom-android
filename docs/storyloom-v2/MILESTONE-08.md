# Milestone 8 — Narrative director and dynamic story progression

Status: implemented on storyloom-v2, pending CI and later live-model/device validation.

## Prerequisite gap and integration boundary

When M8 was requested the branch was at M6 commit 3ed0509d8623352027371b59e2d093d89a9bd329. M7's living-world scheduler/factions/off-screen simulation had not been committed. This milestone deliberately implements the director independently of that missing prerequisite; it does not claim M7 is delivered. The M7 integration point is in TurnOrchestrator, immediately before NarrativeDirector.advance consumes the canonical planned state. The current clock and existing character/social events already work at that boundary. M7 should insert its deterministic simulation events there, before the director snapshot and narration; it must not run during zero-time arc preference commands.

## Architecture

- NarrativeArc/ArcStep definitions are read from optional scenario.source.narrativeArcs. Stable IDs, bounded priorities, parallel arc kinds (mystery, conflict, discovery, personal, relationship, custom), activation and failure conditions, and ordered completion steps. Up to 32 arcs, 12 steps per arc and eight conditions per predicate list. Conditions are AND-combined and read canonical fact equality, world minutes, player location, completed character goals or player-scoped knowledge. A knowledge claim is not promoted to a canonical fact.
- NarrativeState is a branch-local projection containing pacing, last narrative beat, last revision/evidence, per-arc dormant/active/resolved/failed state, current step, deferral flag, last offered turn and selected opportunity. Optional serialization preserves M1–M6 snapshots without rewriting them. Typed event WorldEvent.setNarrative participates in the existing transaction.
- The director advances each arc at most one transition per accepted turn, with failure taking precedence over completion for already active arcs. Terminal arcs are not silently restarted. Multiple arcs progress independently. No arbitrary edits to world facts, player position, character goals, knowledge or social scores; predicates read the state provided by other engines. Player actions and the local simulation are authoritative.
- Pacing is deterministic: opening, quiet, dialogue, exploration, tension, aftermath. Evidence of conflict or explicit harmful social events can change the pacing. No escalation solely because the player has been quiet. No new story opportunity during dialogue, waiting, opening, major arc changes or aftermath. Offers are spaced at least three revisions globally and five per arc, with unoffered/least-recently offered opportunities first, then authored priority and stable ID. Character mode does not receive automatic arc offers.
- Public titles/hints are opt-in; current-step reveal predicates must be satisfied. The narrator receives at most one optional opportunity, no future steps, trigger payloads or hidden arc IDs. Optional authored publicResolution/publicFailure may be supplied at the terminal transition, provided outcomeRevealWhen is satisfied then; up to two outcomes in the prompt. Delayed outcome disclosure/journal presentation is future UI work. Model prose is not proof that a hint was delivered. The narrator is guided, not permitted to impose player choices or invent canonical resolutions.
- PlayerAction.chooseArc uses typed defer/resume metadata, preserving old wire envelopes. It operates on active arcs, does not mutate world state, does not advance fictional time, and consumes zero AI calls. A local acknowledgement is recorded as a meta turn, filtered from the recent scene narrative; no AI extraction or episodic memory is generated for it. Deferral suppresses offers, not later world-driven failure/completion. Other actions continue to use one narration call and the existing optional second observation request.
- The SQLite commit boundary independently recomputes the director state from the exact scenario revision, typed action, committing revision and canonical event prefix. Rejects fabricated outcomes, duplicate director events, meta actions with other world effects and late simulation events after narrative planning. Existing ledger entries without director events remain readable. Failed/cancelled/retried generation uses the existing atomic journal and does not commit tentative arc changes.
- Optional observation extraction happens after planning. Its facts are not automatically canonical; newly accepted knowledge/social evidence can be read by subsequent turns. No new model call, dependency, database schema upgrade or stable main change.

## Authoring example (fixture only, not a rewrite of bundled content)

    "narrativeArcs": [{
      "id": "lost-map",
      "kind": "mystery",
      "priority": 80,
      "publicTitle": "Lost map",
      "activateWhen": [{"kind": "playerAt", "key": "location:archive"}],
      "failWhen": [{"kind": "minuteAtLeast", "key": "clock", "minute": 720}],
      "steps": [{
        "id": "clue",
        "publicHint": "The archivist may know something about the map.",
        "revealWhen": [{"kind": "playerKnows", "key": "A map is missing."}],
        "completeWhen": [{"kind": "factEquals", "key": "map_found", "value": "yes"}]
      }],
      "publicResolution": "The map has been recovered.",
      "outcomeRevealWhen": [{"kind": "playerAt", "key": "location:archive"}]
    }]

Use the exact stable IDs from the immutable scenario. Legacy forks remain preserved as unstructured source data, not automatically converted to forced transitions. All 16 existing stories can use the generic pacing layer. Authored arc definitions, stronger simulation-driven canonical fact events, and optional player-facing arc controls will be added in M7/M10/M11; this is not automatic procedural story creation or natural-language objective completion. No plot, artwork, theme or age changes.

## Verification

M6 run 52233538825 passed repository-wide analysis, then strict analysis stopped on two null-aware collection-element informational lints in relationship_engine_test.dart. Both were corrected in this work; the prior run did not reach tests/build.

Seven tests in test/v2/narrative_director_test.dart cover legacy compatibility, parallel arcs, single-step progression, deterministic reveal gating/offer rotation, deferral/deadlines and public outcomes, quiet/character pacing, deterministic serialization and malformed definitions. Three real-SQLite tests in test/v2/turn_orchestrator_test.dart cover failed/cancelled generation rollback, reopening/fork replay, zero-call idempotent meta actions and forged plans. All use local fixtures and require no API keys.

    flutter analyze --fatal-infos lib/v2
    flutter analyze --fatal-infos test/v2
    flutter test test/v2
    flutter test
    flutter build apk --debug

Do not call M8 verified until the final CI revision passes. M7 remains outstanding, as do narrative-quality evaluation, full device testing, scenario content migration, UI integration and release.
