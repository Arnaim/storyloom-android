# Milestone 5 — Character intelligence and scoped knowledge

Status: implemented on storyloom-v2; final automated verification and live-model/device checks remain required. No release or UI switch.

## Scenario-independent profiles

- CharacterProfile is derived from the immutable scenario revision, with stable actor and goal IDs. Original scenario source, cast names, descriptions, personalities, speech styles, artwork and themes are unchanged.
- Legacy descriptions/personality/profession/speech/backstory and explicit goals/fears/knowledge/secrets are retained. Unauthored structured goals or starting locations are not invented. The 16 bundled scenarios can be adapted without authoring changes; the new catalog regression test checks every actor.
- New or revised scenarios can author a nested character object with ageYears, description, personality, speech_style, profession_class, backstory_hook, values, fears, goals, knowledge, secrets, initialLocationId, and public fields. Goal definitions carry a stable ID, objective, priority (0–100), optional public flag and activity. For example:

    {
      "character": {
        "ageYears": 25,
        "initialLocationId": "location:archive",
        "personality": "Patient and curious.",
        "values": ["Honesty"],
        "goals": [
          {"id": "study", "objective": "Study the archive", "priority": 80, "public": true}
        ],
        "knowledge": ["A private map suggests a route."],
        "secrets": ["A private clue."],
        "public": {"personality": "Curious.", "speech_style": "Measured."}
      }
    }

  Use existing actor IDs for revised identities and increment scenario revision for content changes. Existing timeline scenario definitions remain immutable.
- Mature audience rating never establishes an actor's adulthood. Explicit age and conservative legacy age parsing distinguish minor/adult/unknown; contradictory declarations that indicate a minor remain minor. Unknown age is not treated as adult. Narration receives the age band and age-appropriate portrayal instructions; no age-up transformation or provider safeguard override.

## Persistent dynamic character state

- Event-sourced CharacterState contains activity, mood, tension, energy, goals/status/progress, active goal, revision/minute and evidence. Lazy initialization occurs inside the first successful M5 turn, so earlier checkpoints retain byte-compatible JSON and cancelled opening turns do not seed partial state.
- Initialization, activity, evidence-backed emotional signals and goal transitions are typed local events. Range, monotonic time/revision, single active goal, bounded progress and terminal state validation prevent arbitrary model state patches. The SQLite repository checks initialization against the immutable scenario and new event revisions against the committing turn.
- CharacterEngine ranks independent initiative candidates by authored goal priority, energy/tension and current commitment. At most four new goal activations per accepted non-opening turn. No progress from inactivity or lack of attention. Goals may exist away from the player; activation is planning, not execution. M7 schedules and executes actions, movement and off-screen consequences. M6 supplies relationship evidence and slow-burn social development.

## Individual knowledge and dialogue

- Knowledge records preserve old wire format when new metadata is absent. Authored, witnessed and reported origin; secret flag; source record/speaker; confidence and propagation lineage. Initial authored knowledge/secrets are owned only by their actor. SQL validation matches authored records to scenario seed and initialization.
- Explicit sharing requires the speaker actually hold the source claim, a distinct recipient, co-location or the single abstract one-to-one Character Mode pair, and explicit authorization to disclose a secret. A report preserves the original claim and lineage, lowers confidence by 10 points (bounded at zero), rejects duplicate root for a recipient and never changes canonical facts. Different actors can hold inconsistent beliefs. No global knowledge broadcast.
- PlayerAction.sayTo targets a specific actor; ordinary text mentions do not establish that an NPC heard speech. A sole NPC in Character Mode is an explicit conversational pair. Successful directed speech records the exact bounded utterance in the player's and recipient's scoped knowledge, recipient's memory and activity. Unknown positions in multi-actor world/story mode do not establish co-presence. An unreachable explicit target fails before AI generation.
- ActorPerspective exposes only that actor's profile, state, beliefs and relevance-ranked owned memories to trusted local application callers. The ordinary narrator receives bounded separate actor views, public structured profile fields, visible goal/activity hints and claims whose propagation root is also held by the player. No raw secret/backstory/undisclosed authored knowledge or private NPC memory payload in these views. Legacy personality/speech/occupation remain bounded author portrayal directions because legacy fields mix public/private prose; free-form legacy scenario rules, premise and history can also contain narrative secrets. The system prompt distinguishes actor-local beliefs from reader-visible history; a shared LLM narration call is not a security boundary or semantic guarantee. M10 should separate legacy prose into structured public/private fields during content revision.
- Character initialization, local planning, directed speech and memory capture share M3's atomic journal/ledger finalization. They require zero additional model requests; the existing one narration call and optional second observation extraction remain.

## Verification and limits

M4 final CI run 52230514409 passed repository-wide analysis, then stopped at one informational null-aware collection lint. Fixed in M5 without weakening strict CI. The prior run did not reach tests or APK build.

New test/v2/character_engine_test.dart contains 9 regression tests for all legacy profiles, revision-independent identity, age classification, deterministic initialization, isolated beliefs and memories, explicit disclosure/relay, directed conversation, goal progress, and scoped prompts. Three added real-SQLite cases cover initialization/dialogue replay and branch isolation, failed generation rollback and forged initialization/revision rejection. All tests run without provider credentials.

    flutter analyze --fatal-infos lib/v2
    flutter analyze --fatal-infos test/v2
    flutter test test/v2
    flutter test
    flutter build apk --debug

- Actual character dialogue quality and semantic secret leakage require live-model tests. Private actor planning APIs do not automatically perform extra per-NPC calls. The AI cannot invent authoritative beliefs, goals, or state changes.
- Automatic free-form NPC emotion inference, spontaneous secret disclosure, social/romantic compatibility and goal execution are not completed behavior. M6/M7 provide event evidence, relationship graph, schedules, locations, rumors and autonomous consequences; M8 adds narrative direction.
- No changes to existing prebuilt story text, art, themes, legacy engine, dependencies, production branch or released APK. Verification status must not be called passing until CI completes successfully.
