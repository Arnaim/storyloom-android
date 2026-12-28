# Milestone 9 — experience modes and optional RPG rules

M9 gives Character, Story and Living World distinct deterministic policies over the same transactional engine. Scenarios can constrain available commands and travel, and can opt into a bounded authored RPG ruleset. Player commands select an authored check or item; the local engine resolves mechanics before requesting narration.

Implemented on `storyloom-v2` on 28 December 2026. This is the engine and persistence milestone in the accepted roadmap. Scenario creation/import tools follow in M10, the new reader and controls in M11, and release acceptance remains M14. The existing screens, 16 bundled stories, visual assets and stable `main` are preserved.

## Mode behavior

| Policy per accepted turn | Character | Story | Living World |
| --- | --- | --- | --- |
| Narration emphasis | Selected conversation partner and observable reactions | Scene continuity, player consequences and optional story opportunities | Authored autonomous activity and observable world developments |
| New NPC goal activations | 0 | Up to 2 | Up to 4 |
| Ordinary NPC activity updates | 0 | Up to 4 | Up to 8 |
| Autonomous NPC encounters | 0 | Up to 2 | Up to 4 |
| Due authored world events | 0 | Up to 8 | Up to 8 |
| Character portrayal profiles | One selected partner | Up to 4 | Up to 4 |
| Automatic narrative opportunities | Disabled | M8 spacing and visibility rules | M8 spacing and visibility rules |

The existing fifteen-minute activity and encounter cadences, round-robin cursors, task interruption rules and retained deadline backlog remain in effect. Story mode reduces ordinary background work without discarding due consequences. Character mode suppresses autonomous goal activation and NPC-to-NPC extraction as well as the scheduler. Direct conversation and its evidence-backed relationship changes still work.

Explicit player time is unchanged: speech consumes one fictional minute; ordinary action, continuation and movement consume five; waiting consumes the requested bounded duration. An RPG action uses its authored duration. Opening and storyline defer/resume remain zero-time. Failed or cancelled drafts, reads and app closure do not advance any mode.

Character mode uses an authored focus when provided, the sole NPC in a one-character scenario, or an explicitly addressed NPC in an otherwise unfocused cast. A focus is not evidence of physical presence: the existing co-location rules and sole-NPC abstract conversation exception still govern hearing and social events. A remote focus receives only a scoped static portrayal profile, without private activity, mood, energy, goals or an invented encounter. No partner is silently selected from an unfocused multi-character cast.

## Scenario freedom policy

The optional `source.experience` object accepts these fields:

| Field | Meaning |
| --- | --- |
| `allowedModes` | Nonempty list drawn from `character`, `story`, `livingWorld`; absent means all modes |
| `allowedActions` | List of `say`, `act`, `continueStory`, `wait`, `move`, `rpg`; absent means all normal command kinds; empty permits only valid opening and arc preferences |
| `entryLocationId` | An existing location used on the first normal planned turn if the player has no location |
| `focusActorId` | An existing NPC that scopes Character-mode dialogue and portrayal |
| `allowedLocationIds` | Optional destination allowlist; an empty list blocks travel |
| `travelLinks` | Optional directed `{from,to}` routes; an empty list blocks travel; explicit `from:null` means only an unknown origin, never a wildcard |

Unknown fields, duplicate modes/actions/routes/locations, unknown references, contradictory destination constraints and oversized lists are rejected. Mode eligibility is checked before creating an adventure and again during planning. Opening is still valid only at genesis. Arc defer/resume are preferences, so disabling physical `act` commands does not disable them.

Entry placement is an ordinary event in the accepted turn, not a mutation of the genesis snapshot. A failed first turn leaves the initial location unknown. Local memory curation may precede the first normal turn without consuming the entry placement. Movement policy applies to explicit movement commands; prose such as “I teleport to the vault” does not move the canonical player or bypass a route restriction.

Missing experience policy retains permissive command and known-location movement behavior. No freedom restrictions are inferred from legacy prose. Narration receives the allowed command kinds, currently legal travel destinations and mode guidance. These rules constrain mechanical behavior while leaving creative prose to the narrator.

## RPG opt-in and authored mechanics

`ScenarioDefinition.rpgEnabled` is permission, not a complete ruleset. Canonical RPG mechanics require both that flag and a valid nonempty `source.rpg` definition. Supplying rules while the flag is false is rejected. A flag without structured rules creates no health, mana, equipment, skill or leveling assumptions.

This matters for the legacy catalog: 15 stories have the RPG flag enabled, but none supplies typed mechanics. All 16 retain their original source and absent RPG projection. Free-form legacy attributes and prose are not converted into executable rules or model-generated stat changes.

The new definition supports:

- Named player resources with an initial value and maximum.
- Named skills with fixed bounded modifiers.
- Consumable items with initial quantity, quantity cap, duration and explicit resource restoration.
- Explicit checks with a skill, difficulty, duration, resource costs, optional required location and canonical fact prerequisites.
- Separate authored success and failure effects: resource changes, item rewards, facts, XP and optional public result text.
- A bounded attempt limit per check, defaulting to one attempt regardless of success or failure.
- Optional strictly increasing XP thresholds for levels. XP without thresholds can be tracked without creating a leveling system. Levels do not silently change resources or skill modifiers.

The command API is `PlayerAction.check(checkId)` and `PlayerAction.useItem(itemId)`, backed by `RpgCommand`. Its serialized envelope contains only a command kind and an authored ID. Extra caller fields such as a roll, difficulty, quantity, reward, damage or success result are rejected. Existing action envelopes remain unchanged.

A check first validates its location, facts, remaining attempts and ability to pay all costs. It spends costs, advances the timeline's deterministic gameplay RNG once, compares `d20 + modifier >= difficulty`, and applies exactly the selected authored outcome. There are no implicit natural-one failures or natural-twenty successes. Costs apply on either result; resource effects clamp to zero and their authored maximum, inventory rewards to quantity caps. Attempt limits bound repeated rewards. A consumable spends exactly one owned unit, restores the specified resources up to their caps, and uses no RNG. An unavailable or completely wasted consumable is rejected before narration.

All amounts are integers. Current definition limits are 16 resources, 32 skills, 32 items, 64 checks, 50 XP thresholds, eight fact prerequisites/effects per map, and ten attempts per check. Resource and item caps are at most 1,000,000; individual XP awards are at most 1,000,000; accumulated XP is bounded at 1,000,000,000. Skill modifiers are between -20 and 20, difficulty between 1 and 40, and action duration between 1 and 1,440 minutes. Text, references, payloads and world-clock arithmetic are bounded and validated.

This foundation can express an authored risky action or damage consequence. Resource names do not imply hidden rules: zero health does not automatically end a game. It does not add a tactical combat system, equipment slots, automatic quests, free-form reward inference or a new AI call. M8 continues to own narrative arcs. Authored RPG facts feed its conditions in the same accepted turn.

## Determinism, persistence and authority

`WorldState.rpg` is an optional immutable projection containing resources, inventory, XP, level, attempts and the last exact outcome. It remains omitted from older snapshots. The initial projection is lazily created by an ordinary `setRpg` event at the previous checkpoint revision, allowing a first-turn check to produce a later projection in the same atomic transaction. Subsequent RPG projections require strictly increasing revisions and exact current world minutes. The SQLite schema stays at version 2.

The gameplay random sequence uses `next = (seed * 16807) % 2147483647`, mapping each check to `1 + next % 20`. The existing maximum permitted seed, equal to the modulus, is normalized to one before stepping to avoid a zero state. This is deterministic game randomness; it is not used for security. A check records both the next random state and its exact roll, modifier, difficulty, total, result, actual deltas and turn evidence. Neither narration nor replay rolls again.

The shared `LocalTurnPlanner` now validates the mode and rules, initializes characters/entry/RPG data when needed, applies the explicit action and RPG result, plans directed social effects, executes the mode's bounded simulation, then advances the narrative director. The orchestrator requests narration only after this pure plan succeeds. SQLite independently recomputes and compares the full ordered local prefix before committing it with narration and observations.

Missing, altered, reordered, duplicated or appended mechanical events are rejected. Character mode also rejects social events appended after the required local prefix; legitimate player conversation effects are already in that prefix. This closes a low-level commit bypass independently of the orchestrator's extraction policy. Raw legacy commits cannot write a new RPG projection or rewrite a managed random stream. For scenarios with new experience or RPG rules, raw gameplay events are rejected even before initialization; existing local memory curation remains available. Untyped compatibility behavior for older unconfigured scenarios is retained. An optional observation response can add only its existing allowlisted evidence; a model-provided RPG patch invalidates the draft.

Failure, cancellation, invalid extraction or an insufficient required-context budget leave location, time, inventory, attempts, facts and RNG unchanged. Explicit retry starts from the same committed seed and obtains the same mechanical outcome. Committed request IDs are idempotent. Forks inherit the selected checkpoint's rules and state, then spend resources and advance their own stream independently. Historical replay reduces stored events without running new rules or calling a model.

## Narration and information boundaries

Current resources and owned item labels/quantities are required bounded context. XP and level information appear only when the authored rules use that progression. The current check or consumable result is also required context and cannot be silently dropped to fit a budget. Ordinary later turns do not repeat an old result as a new action. The narrator is instructed to describe the recorded result, without rerolling, awarding additional loot, spending another item or inventing numerical mechanics for an unconfigured scenario.

Future check definitions, hidden prerequisites, unselected success/failure text, private canonical facts, zero-quantity future loot and NPC secrets are not copied into this context. A performed result may reveal only its own authored public text and mechanical outcome. RPG turns do not receive an unrelated automatic M8 opportunity on top of their resolved action; public arc consequences still appear normally.

## Authoring example

For a new scenario revision with `rpgEnabled: true`, locations `hall` and `vault`, the following is a `source` fragment. It does not rewrite the bundled scenarios.

```json
{
  "experience": {
    "allowedModes": ["story", "livingWorld"],
    "allowedActions": ["say", "act", "continueStory", "wait", "move", "rpg"],
    "entryLocationId": "hall",
    "allowedLocationIds": ["hall", "vault"],
    "travelLinks": [
      {"from": "hall", "to": "vault"},
      {"from": "vault", "to": "hall"}
    ]
  },
  "rpg": {
    "resources": [
      {"id": "health", "label": "Health", "initial": 6, "max": 10},
      {"id": "stamina", "label": "Stamina", "initial": 8, "max": 8}
    ],
    "skills": [
      {"id": "craft", "label": "Craft", "modifier": 3}
    ],
    "items": [
      {
        "id": "tonic", "label": "Tonic", "initial": 1,
        "maxQuantity": 5, "minutes": 1, "effects": {"health": 3}
      }
    ],
    "checks": [
      {
        "id": "open-lock", "label": "Open the archive lock",
        "skill": "craft", "dc": 12, "minutes": 5,
        "locationId": "hall", "costs": {"stamina": 2}, "maxAttempts": 1,
        "success": {
          "facts": {"archive_open": "yes"}, "xp": 50,
          "text": "The archive lock opens."
        },
        "failure": {
          "resources": {"health": -1},
          "text": "The jammed mechanism snaps back; the lock remains closed."
        }
      }
    ],
    "xpThresholds": [50, 150, 300]
  }
}
```

## Verification

Local verification used Flutter 3.50.4 and Dart 3.14.4. The full `flutter test --no-pub --reporter expanded` suite passed with **174 tests**, including **45 new M9 tests**: 13 policy tests, seven mode integration tests, 14 RPG unit tests and eleven SQLite/orchestrator integration tests. The additional Character-mode storage regression was confirmed to fail before its guard was added and passes with the fix.

| Local gate | Result |
| --- | --- |
| Full Flutter suite, including legacy and widget tests | 174 passed |
| Strict analysis of all v2 source and tests | Passed with no issues |
| Repository-wide analysis | Passed; the same 11 legacy informational lints remain |
| Exact baseline preservation of seed stories, theme, covers, branding and fonts | Passed |
| Patch whitespace checks | Passed |

The [v2 branch workflow](https://github.com/Arnaim/storyloom-android/actions/workflows/storyloom-v2-ci.yml) independently repeats preservation, analysis and the full test suite, then builds the Android debug APK on each push. Its commit-specific run is the Android packaging evidence; local test success alone is not a claim of Android build success.

Tests exercise all three actual mode plans, deadline parity, bounded activity and encounters, required focused context without remote state leakage, entry/travel restrictions, schema rejection, exact command envelopes, resource costs and clamping, one-shot and bounded checks, consumable exhaustion, progression, fixed random outcomes and numeric limits. Real SQLite/orchestrator tests cover first-command initialization, failure/retry/idempotency, cancellation/restart, independent forks, canonical replay, required current results, hidden future rulebooks, M8 fact integration, forged event prefixes, raw bypass rejection, preserved memory curation and all 16 unchanged legacy scenarios.

No live provider key is required for these deterministic tests. Android debug packaging and later device acceptance are separate gates; M9 does not publish a signed APK or merge stable `main`.
