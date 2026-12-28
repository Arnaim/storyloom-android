# Milestone 6 — Social and relationship engine

Status: implementation committed on the isolated storyloom-v2 branch. Automated verification of the final revision is required; live-model and device validation remain deferred.

## Directional relationship graph

- Relationships are sparse directed edges between any two valid actors, including NPC-to-NPC, not player-centric affection meters. A->B and B->A may differ. The existing score-only M1-M5 wire representation is still readable. New managed edges attach optional SocialProgress with first/last fictional minute, last revision/evidence, familiarity and positive-experience cooldowns, meaningful-experience count, and individual romantic stance. Old snapshots remain byte-compatible.
- Nine bounded dimensions: familiarity, trust, affection (nonsexual social warmth), respect, attraction, resentment, fear, rivalry and jealousy. Defaults are neutral/cautious, not invented prior relationships. No automatic decay due to lack of player attention, no real-time progression, and no automatic reciprocity.
- Typed social signals include conversation, gratitude, apology, encouragement, insult, help, kept promise, shared success, betrayal, threat, competition, jealousy, respected boundary and explicit interest/decline/reopen. Conversation only increases familiarity, at most once every five fictional minutes. Reassuring words have a 15-minute cooldown and low caps; meaningful positive experiences have a 30-minute cooldown. Negative evidence has immediate directional consequences. Jealousy is never inferred merely from another relationship or absence.
- SocialInteraction is an event with immutable policy inputs, valid encounter, committing revision and turn evidence. The reducer rejects unknown/self/remote actors, duplicated/out-of-order updates and attempts to overwrite a managed edge with the legacy setRelationship command. SQLite rederives the policy from the stored immutable scenario and validates evidence/revision. It rejects raw attraction writes and player romantic-stance changes without the corresponding explicit player action.
- All updates participate in the existing atomic turn, journal, memory and replay flow. No new database schema or dependency.

## Data-driven personalities and slow-burn development

New scenario revisions can optionally supply:

    character: {
      ageYears: 25,
      values: ["loyalty", "curiosity"],
      social: {
        openness: 60, warmth: 65, caution: 55,
        forgiveness: 40, competitiveness: 35,
        romancePace: 45, romanceEnabled: true
      },
      romanceWith: ["player", "npc:another"]
    }

The optional romanceWith list is an explicit allowed-counterpart list, not an assumption about orientation. The fictional player role can provide playerSocial: {ageYears, values, traits, romanceWith}. The scenario can disable romance with romanceEnabled: false. Legacy prose and stories are not rewritten or heuristically assigned trait numbers; their local social traits use neutral defaults, and their existing personalities remain narrator portrayal guidance.

Compatibility uses overlap in explicitly authored values, with a neutral default for missing values. Attraction never increases simply because of time, repetition, friendliness or experience count. Expressing interest through the managed state requires both roles to be confirmed adults, authored preferences permitting the pair, compatible values, trust/respect/familiarity thresholds, at least 3–7 distinct positive experience events spaced in world time, and at least 180–480 fictional minutes since the first encounter, depending on the character's romance pace. High fear/resentment or a declined counterpart blocks escalation. Each actor's interest is separate; a mutual-interest state requires both independently express it. Rejection clears that actor's attraction and blocks the other actor's escalation. Only the holder can explicitly reopen their boundary. Harmful experiences may end interest. No inferred consent or automatic committed relationship.

The legacy scenarios lack a structured player-role age, so managed player romance is intentionally unavailable for those roles until an explicit fictional adult age is provided through later character/scenario setup. This is independent of the audience rating and does not alter existing ages or provider policies. No age-up transformations.

## Turn integration and visibility

- A neutral directed conversation (including the explicit one-to-one Character Mode pair) updates only mutual familiarity. PlayerAction.socialTo supports explicit thank/apologize/encourage/insult/interest/decline/reopen gestures. Meaningful gestures affect the listener's perspective; an interest or boundary is the speaker's own explicit choice. No guess from free-form dialogue; no extra mandatory AI request.
- The existing optional second observation request can also return up to two witnessed NPC-to-NPC social proposals. Only visible co-located NPC IDs, an allowlisted non-romantic signal, an exact short quote naming both actors, distinct direction and valid scope are accepted. No numeric model deltas or inferred consent, secret feelings or player choices. Previously recorded exact quotes do not award repeated experiences. Relationship memories retain original evidence and ownership. Invalid proposals fail the existing atomic turn rather than silently applying uncertain changes. Exact quote validation is not semantic proof; live-model behavior needs testing.
- Ordinary narration gets bounded qualitative relationship guidance for confirmed scene participants, not private scores or remote graph entries. Boundary and mutual-interest guidance is not permission to reveal private feelings. Outgoing edge inspection is available to trusted local callers; optional detailed-statistics UI arrives later.
- Autonomous NPC activity scheduling, goal execution and off-screen social events are M7. M6 provides the deterministic event/reducer API to support them. Legacy stories contain unstructured prior relationships; automatic migration into structured initial edges is deferred to scenario authoring. This does not change existing text or world art.
- No extra model calls for local state, no hidden paid fallback, no changes to stable main or the production APK.

## Verification

Milestone 5 final CI run 52231730370 completed successfully: repository-wide analysis, strict v2 analysis, all unit/widget tests and Android debug build passed.

New test/v2/relationship_engine_test.dart contains 10 regression cases covering historical wire compatibility, 240 conversations without automatic affection/attraction, directional trait-dependent experience changes, cooldowns, conflict/fear/jealousy/no absence decay, slow-burn mutual interest and rejection, age/preference gating, explicit gestures, witnessed evidence and deduplication, scoped portrayal, and deterministic event/projection replay. Three additional SQLite integration cases in test/v2/turn_orchestrator_test.dart cover atomic social state and replay, optional NPC extraction, and forged policy/player stance rejection. These are scripted/local tests and require no provider credentials.

Run:
    flutter analyze --fatal-infos lib/v2
    flutter analyze --fatal-infos test/v2
    flutter test test/v2
    flutter test
    flutter build apk --debug

The final M6 CI result must be observed before calling this milestone verified. No device/live-provider testing or public release has been performed.
