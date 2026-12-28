# Milestone 8 — Narrative director and dynamic story progression

Status: implemented on storyloom-v2, integrated with M7, and verified by the combined analysis, 129-test suite and Android debug build in [run 52237007134](https://github.com/Arnaim/storyloom-android/actions/runs/52237007134). Live-model/device acceptance remains later work.

## Integration with Milestone 7

M8 was initially implemented before M7. The living world scheduler is now integrated through `LocalTurnPlanner`, which applies deterministic NPC activity, due events and scoped information propagation before `NarrativeDirector.advance` reads the canonical state. M7 and M8 share atomic turn finalization and branch replay. Zero-time arc preference commands skip simulation. See [M7's report](MILESTONE-07.md) for authoring, limits and the combined verification gate.

## Architecture

- NarrativeArc/ArcStep definitions are read from optional scenario.source.narrativeArcs. Stable IDs, bounded priorities, parallel arc kinds (mystery, conflict, discovery, personal, relationship, custom), activation and failure conditions, and ordered completion steps. Up to 32 arcs, 12 steps per arc and eight conditions per predicate list. Conditions are AND-combined and read canonical fact equality, world minutes, player location, completed character goals or player-scoped knowledge. A knowledge claim is not promoted to a canonical fact.
- NarrativeState is a branch-local projection containing pacing, last narrative beat, last revision/evidence, per-arc dormant/active/resolved/failed state, current step, deferral flag, last offered turn and selected opportunity. Optional serialization preserves M1–M6 snapshots without rewriting them. Typed event WorldEvent.setNarrative participates in the existing transaction.
- The director advances each arc at most one transition per accepted turn, with failure taking precedence over completion for already active arcs. Terminal arcs are not silently restarted. Multiple arcs progress independently. No arbitrary edits to world facts, player position, character goals, knowledge or social scores; predicates read the state provided by other engines. Player actions and the local simulation are authoritative.
- Pacing is deterministic: opening, quiet, dialogue, exploration, tension, aftermath. Visible public arc changes or witnessed/player-involved harmful social events can change the pacing. Hidden arc transitions and remote arguments do not change public pacing or opportunity spacing. No escalation solely because the player has been quiet. No new story opportunity during dialogue, waiting, opening, major arc changes or aftermath. Offers are spaced at least three revisions globally and five per arc, with unoffered/least-recently offered opportunities first, then authored priority and stable ID. Character mode does not receive automatic arc offers.
- Public titles/hints are opt-in; current-step reveal predicates must be satisfied. The narrator receives at most one optional opportunity, no future steps, trigger payloads or hidden arc IDs. Optional authored publicResolution/publicFailure may be supplied at the terminal transition, provided outcomeRevealWhen is satisfied then; up to two outcomes in the prompt. Delayed outcome disclosure/journal presentation is future UI work. Model prose is not proof that a hint was delivered. The narrator is guided, not permitted to impose player choices or invent canonical resolutions.
- PlayerAction.chooseArc uses typed defer/resume metadata, preserving old wire envelopes. It operates on active arcs, does not mutate world state, does not advance fictional time, and consumes zero AI calls. A local acknowledgement is recorded as a meta turn, filtered from the recent scene narrative; no AI extraction or episodic memory is generated for it. Deferral suppresses offers, not later world-driven failure/completion. Other actions continue to use one narration call and the existing optional second observation request.
- The SQLite commit boundary independently recomputes the complete local prefix, including world simulation and director state, from the exact scenario revision, typed action and committing revision. Rejects fabricated outcomes, duplicate director events, meta actions with other world effects and late simulation events after narrative planning. Existing ledger entries without director events remain readable. Failed/cancelled/retried generation uses the existing atomic journal and does not commit tentative arc changes.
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

Use the exact stable IDs from the immutable scenario. Legacy forks remain preserved as unstructured source data, not automatically converted to forced transitions. All 16 existing stories can use the generic pacing layer. M7 now supplies structured simulation-driven canonical fact events. Broader arc authoring and player-facing controls remain M10/M11; this is not automatic procedural story creation or natural-language objective completion. No plot, artwork, theme or age changes.

## Verification

M6 run 52233538825 passed repository-wide analysis, then strict analysis stopped on two null-aware collection-element informational lints in relationship_engine_test.dart. Both were corrected in this work; the prior run did not reach tests/build.

Nine tests in test/v2/narrative_director_test.dart cover legacy compatibility, parallel arcs, single-step progression, deterministic reveal gating/offer rotation, deferral/deadlines and public outcomes, quiet/character pacing, hidden-arc and offscreen social privacy, deterministic serialization and malformed definitions. Three real-SQLite tests in test/v2/turn_orchestrator_test.dart cover failed/cancelled generation rollback, reopening/fork replay, zero-call idempotent meta actions and forged plans. All use local fixtures and require no API keys.

    flutter analyze --fatal-infos lib/v2
    flutter analyze --fatal-infos test/v2
    flutter test test/v2
    flutter test
    flutter build apk --debug

The initial M8 run stopped on two nullable-field compilation errors and one strict lint; these are corrected with M7. Combined verification is recorded in [M7's report](MILESTONE-07.md). Narrative-quality evaluation, full device testing, scenario content adaptation, UI integration and release remain later work.
