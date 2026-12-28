# Milestone 7 — living world simulation

M7 adds a deterministic local world scheduler to the `storyloom-v2` engine and connects it to M8's narrative director. It runs inside the existing staged turn transaction: either narration and the entire planned world update commit together, or none of them do. No wall-clock timer or additional model request is involved.

Status: implemented and verified on 28 December 2026. The full analysis, test and Android build gates passed for code commit [`1f05fbc7`](https://github.com/Arnaim/storyloom-android/commit/1f05fbc7eeea49f8ef59c573a1b6f579cdbb6f24).

## Turn and storage contract

`LocalTurnPlanner` now owns the shared pre-narration sequence: character initialization, explicit player action/time, directed character and relationship events, autonomous simulation, then narrative direction. The orchestrator uses this plan before asking for narration. SQLite independently recomputes the complete ordered prefix from the saved scenario revision and typed player action before accepting a new turn. Missing, changed, reordered, duplicated or appended simulation effects are rejected; an apparently plausible final snapshot is insufficient.

The optional `WorldState.simulation` checkpoint stores the last simulation revision/minute, actor and encounter cursors, and per-actor/per-task fictional work clocks. Its presence also records that authored one-shot events have been seeded. `setSimulation` is a versioned ordinary world event, persisted with all effects, observations, queue removals and narration. Existing snapshots without the field keep their prior wire representation. Historical replay applies saved events and never reruns today's scheduler. The v2 SQLite schema remains version 2; the legacy database is not involved.

Opening and M8 defer/resume commands perform no autonomous work. Character Mode also leaves the world scheduler inactive while explicit player actions retain their normal time semantics. Reads, navigation, app closure, failed generation and cancellation do not advance the world. Explicit retry plans from the same committed checkpoint; committed request IDs remain idempotent. Forks inherit the queue and cursors at their chosen checkpoint and progress independently.

## Bounded scheduling

| Work | Per accepted timed turn |
| --- | --- |
| Due authored events | Up to 8; remaining or temporarily blocked work stays queued |
| Ordinary NPC activity updates | Up to 8, using a persisted round-robin cursor |
| NPC encounters | Up to 4 confirmed local pairs, with a separate persisted cursor |
| Activity cadence | At least 15 fictional minutes between ordinary updates for an actor |
| Encounter cadence | World minute 15 or later for first contact; at least 15 fictional minutes between later encounters for a pair |
| Task progress | At most one authored step for a selected actor; each step adds at most 25 percentage points |

Due work has a stable order by execution eligibility, original authored deadline, and ID. Original deadlines remain an ordering tie-breaker when overdue work is first initialized in an older checkpoint. Unknown queue kinds belong to other subsystems and are retained rather than silently removed. A known world-event queue entry must match its immutable definition.

Work is sampled at the final minute of the explicit player action. A long wait gives each selected actor at most one execution opportunity; it does not invent hundreds of intermediate actions or run an unbounded catch-up loop. All NPC movement finishes before autonomous encounters. An explicitly addressed conversation partner is protected from autonomous movement and activity replacement for that turn. A conflicting timed event stays queued as a whole while unrelated eligible work may proceed.

## Routines, goals and consequences

Optional structured definitions live in `ScenarioDefinition.source.worldSimulation`. Daily routines specify activity and location by minute of the fictional day. Task rules link an authored actor goal to a location, duration, prerequisites and bounded progress. Completion can establish explicit authored facts that M8 evaluates in the same turn. Task work requires the relevant location, activity, goal and prerequisites; interruption, arrival or a newly activated goal starts a fresh work interval. Authored routine breaks inside a long wait also reset the work clock, even if the actor ends at the original work location. Rest can restore an actor's local energy; task effort consumes it. There is no relationship decay for being unmentioned.

Unstructured legacy goal text is never treated as executable instructions. Such characters may adopt their existing goal activity or rest, but arbitrary objectives are not automatically completed. Unknown locations stay unknown. No simulation rule moves the player, supplies their dialogue, chooses their story route or creates romantic interest.

NPCs with a valid shared location and available activity may have a neutral conversation. The existing relationship reducer updates directional familiarity under its limits. It does not grant automatic affection, attraction, consent or romance. A directional pair receives at most one social update per revision. The optional narration extraction is told which visible directions were already planned; a mechanically valid duplicate is ignored after validation, while invalid evidence or forbidden signals still fail.

## Observation and information flow

Facts and private NPC activity remain canonical local state. They are not dumped into narrator prompts. An explicit public notice is available only through its authored channel: a world-wide announcement or a specified witness location. Up to eight actual NPC witnesses of a timed local notice can retain a scoped nonsecret observation and later report it. A task's completing actor can retain its authored public outcome. Private developments without a public notice do not become rumors automatically.

An encounter may transmit one existing nonsecret claim of up to 600 characters that the recipient does not already hold. The source record and speaker are preserved; report confidence drops by ten points, and a reported belief never becomes an objective fact. Sources are frozen before the encounter phase, preventing a newly heard rumor from traversing several NPCs during the same turn. The player receives the same actually spoken claim only when present to overhear it. Secret records are excluded from autonomous sharing.

New player-visible developments are required, bounded narration context in the current turn, retaining whether they were witnessed or reported. Remote actor activity, mood, energy and active-goal fields are omitted from character portrayal. M8 pacing now also excludes hidden arc changes and remote arguments, so those events cannot leak indirectly through tension or aftermath instructions.

## Authoring example

The following is a `source.worldSimulation` fragment for a **new scenario revision** with existing actor `archivist`, location `archive`, and goal `sort-records` whose activity is `work`. The archivist's authored knowledge includes the blue-shelf claim used by the task. It does not modify the 16 bundled scenarios.

```json
{
  "timedEvents": [
    {
      "id": "archive-opens",
      "dueMinute": 0,
      "facts": {"archive_open": "yes"}
    },
    {
      "id": "archive-closes",
      "dueMinute": 120,
      "facts": {"archive_open": "no"},
      "publicNotice": "The archive closes for the evening.",
      "witnessLocationId": "archive"
    }
  ],
  "routines": [
    {
      "actorId": "archivist",
      "segments": [
        {"minuteOfDay": 0, "locationId": "archive", "activity": "work"},
        {"minuteOfDay": 120, "locationId": "archive", "activity": "rest"}
      ]
    }
  ],
  "tasks": [
    {
      "id": "sort-records-task",
      "actorId": "archivist",
      "goalId": "sort-records",
      "locationId": "archive",
      "durationMinutes": 15,
      "progress": 25,
      "requiresFacts": {"archive_open": "yes"},
      "requiresKnowledge": ["The blue shelf contains the records."],
      "completionFacts": {"records_sorted": "yes"},
      "publicNotice": "The archivist finishes sorting the records."
    }
  ]
}
```

Definitions reject unknown fields, unknown actors/locations/goals, duplicate IDs, duplicate task rules for the same actor and goal, player-targeted simulation actions, and oversized collections. Current limits are 256 NPCs, 64 timed events, 32 routines, 32 tasks, eight routine segments and eight combined effects per timed event. Task durations and all clocks are bounded. Public text is explicitly authored; no free-form LLM output is accepted as a world command.

## Verification

Nineteen pure scheduler tests cover due boundaries, retained backlog, ordering, fair work budgets, routines/tasks, deterministic replay, scoped rumors, secrets, unambiguous knowledge IDs and no-op actions. Seven SQLite/orchestrator integration tests cover rollback on failure/cancellation, idempotency, restart/forks, forged event rejection, zero-call metadata turns, visible current-turn context, M7-to-M8 consequences, and invalid authoring failing before an AI call. M8's earlier nullable-field compile errors and strict lint were corrected, with two added pacing-privacy regressions. One further relationship test covers extraction overlapping a planned encounter. These 29 added regressions passed with the existing suite.

GitHub Actions [run 52237007134](https://github.com/Arnaim/storyloom-android/actions/runs/52237007134) completed successfully on the code commit above, using Flutter 3.50.4 and Dart 3.14.4:

| Gate | Result |
| --- | --- |
| Exact preservation of seed stories, theme, covers, branding and fonts | Passed |
| Repository-wide analysis | Passed; 11 existing legacy informational lints remain nonfatal |
| Strict analysis of `lib/v2` and `test/v2` | Passed with no issues |
| Full `flutter test` suite | **129 tests passed** |
| `flutter build apk --debug` | Passed; produced `build/app/outputs/flutter-apk/app-debug.apk` |

Standalone local Dart analysis also passed for all v2 source/tests with fatal infos enabled. No live provider keys were used. The Android result verifies packaging; it is not a signed production release or device acceptance test. This verification-record follow-up changes documentation only.

## Scope and remaining milestones

This is engine and persistence work in the v2 branch. The current bundled stories retain their source, art and visual theme; their unstructured goals receive conservative local activity behavior. Authored routines, timed developments and task outcomes are opt-in structured scenario data. Scenario authoring/import tools and wider content adaptation belong to M10; the new reader and world views belong to M11. M9 adds the remaining experience-mode and optional RPG policies. M12 addresses longer-session performance and broader hardening. Live model quality and device acceptance remain later gates; a debug build is not a production release.
