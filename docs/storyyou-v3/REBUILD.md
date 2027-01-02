# StoryYou 3.0 — Roleplay-first rebuild

## Release gate

The owner's primary complaint is an engine failure, not an artwork problem: the model ignores the user's actual input, replies incoherently and exceeds the story's established bounds. Do not merge or publish a rebuild just because unit tests or an APK build succeed. Verify live multi-turn roleplay with a supported free-tier model, then test app exit/reopen on Android.

Keep the current main/release intact, the 14 story concepts and existing art, optional RPG, local storage, provider cancellation, API limits, and secure credential handling. Reuse the useful original Storyloom prompt, narration-first and memory concepts, not its unsafe wholesale state extraction. Public UX references: Isekai Zero, OOC, SillyTavern. Their proprietary implementations are not assumed.

## Implemented foundation (not release-verified)

- Single roleplay composer: unmarked text is speech; asterisk-delimited text is narrated behavior/thought; mixed messages preserve segment order and exact original text. Escaped asterisks are literal; malformed delimiters fail before a request.
- Explicit listener receives only spoken text. Mixed input's existing mechanical envelope is an act, not a new incompatible enum. A mixed conversational turn advances one minute, rather than the old five-minute action default.
- Canon/previous scene retained in prompt packing, latest input last, clearer direct-response and player-agency instructions. Existing JSON budget accounting remains intact.
- SQLite schema v4 adds activity ordering. One library Chats entry per adventure ID, choosing the latest active internal branch. Commits and new conversations update the order in the same transaction. Other paths remain accessible through advanced timeline tools. Restore uses the exported selected timeline. Pre-v4 saves have no activity metadata, so the initial selection falls back to insertion order.
- Reader renders a continuous transcript including previous player messages and narration, with older-message paging. Only accepted replies enter the transcript. Reopen is read-only and does not call the model.
- Added/updated regression tests for input, listener knowledge, prompt ordering, active chat selection and reopening. CI and live-model tests remain required.

## M4 — narrative-first foundation

- Free-form roleplay uses persisted simulation rules v3 in every story, including RPG-enabled stories. Short exchanges advance one minute without preemptive scheduled developments or goal activation. Explicit mechanical actions (including wait, travel controls and RPG checks) retain the established rules; pending autonomous developments remain queued until such a turn. This is a provisional pacing policy, not the final living-world design.
- A single unambiguous first-person movement segment to a uniquely named, policy-allowed location can receive a private ARRIVED/STAY outcome marker in the same narration request. The marker is stripped before the transcript and storage. The world commit revalidates the complete allowed plan; an invalid/missing outcome cannot silently move the player or commit a partial reply.
- Current limitations: movement matching is deliberately narrow (single English action segment, no mixed speech, known location only). No general semantic coherence proof, free-form NPC relocation or full narrative state extraction yet. Explicit RPG checks and costs remain deterministic. These limitations must be addressed before claiming the engine defect is resolved.
- Prior CI completed static analysis and 540 tests, with two SQLite migration-fixture failures due to an already-present activity_order column. The migration is now idempotent for that column/index; a new CI run is required to verify the fix.

## M5 — scoped character intelligence

- V3 ordinary speech can infer a sole confirmed local listener or a uniquely addressed local NPC (full/first-name vocative). Ambiguous group dialogue, multiple speech segments and remote addressees are not silently attributed to everyone. Mixed messages share only speech.
- Present actors receive bounded, relevant nonsecret authored lore and their own evidence-backed prior conversations or observed social interactions. Unshared secrets, raw private profiles, unrelated memories and remote actor knowledge remain outside the narration context. Reports are not confirmed facts.
- Public available goals guide portrayal without activating a plot. Confirmed-away NPCs are distinguished from unknown presence. Nearby characters may speak to one another without the whole cast revolving around the protagonist.
- Authored player role restored to the v3 prompt. Existing optional social extraction remains the only general persistent NPC-to-NPC social inference; broader narrative validation and state changes remain incomplete.
- M4 strict analyzer warnings were fixed. New automated regressions and live-model behavior remain unverified at this commit.

## M6 — long-term memory and authored lore

- Accepted transcript search retrieves exact passages around current-message keywords from the selected conversation and its inherited prefix. Future/discarded branches and other chats are excluded. SQLite filters bounded candidates; actual input/narration text is checked again locally. Excerpts are not generated memories or global NPC knowledge.
- Only a few retrieved excerpts enter the existing context budget, with pinned memories and the immediate scene protected. Ordinary roleplay needs no extra model call. Relevant open promises get priority, including spoken commitments in mixed messages; private thoughts never become promises.
- Internal v3 chapter digests cover the available 12-turn interval chronologically and preserve their original evidence. They remain memory compression, not user-visible save slots. Accepted travel locations and known conversation targets are linked to episode evidence.
- Authored current/requested location descriptions and relevant public setting passages can be retrieved without sending raw location data or hidden NPC lore.
- Search is lexical and bounded; it cannot guarantee semantic recall, and SQLite's default case folding is limited for some scripts. Live long-session evaluation and Android performance remain required. Editable pinned notes and correction controls still need their user-facing transactional flow (M7).
- Prior CI passed strict analysis and 548 tests with one old schema-version assertion (3 versus 4); the assertion now tracks the actual schema constant.

## M7 — reply validation and user correction

- V3 ordinary roleplay and directed rewrites undergo conservative structural checks before observation extraction and atomic commit: explicit protagonist speech, quoted named dialogue from confirmed-away actors, substantial exact repetition of the previous scene after changed input, and leaked OOC/structured metadata. Failed replies cannot alter accepted transcript or memory; retry remains a deliberate user action. A streamed draft may appear temporarily, then clears on failure. These checks do not establish semantic correctness or detect every kind of agency violation.
- Compact latest-reply controls: regenerate, correct reply (one-time out-of-character direction), and edit the latest free-form player message. Successful rewrites replace the active path under the same chat entry; rejected/cancelled rewrites preserve the original. Earlier revisions remain available in the advanced timeline inspector. Editing arbitrary earlier bubbles is not yet exposed directly.
- A single editable 1600-code-unit narrator note belongs to each independent chat, not an NPC, chapter, or individual alternate path. It saves locally without advancing the story or calling a model. New requests snapshot it in the journal so exact retry is stable. Notes and rewrite directions are distinct from fictional input and subject to authored constraints. Notes survive reopening and portable backup/restore; legacy backups without the optional field still work. Older releases may reject note-bearing backups.
- Added regression tests for invalid response rollback, one-chat replacement, correction separation and persistent notes. Need CI plus live model tests before release.

## M8 — chat reader refinement (art and stories frozen)

- Owner decision: preserve all current artwork, artwork rendering, and existing story content unchanged for the test release. The owner will supply replacement artwork and updated stories later. Do not rewrite scenarios or regenerate art as part of this rebuild.
- Reader displays marked roleplay actions/thoughts in italic text and distinguishes player bubbles from narrator replies. Formatting is presentation-only and retains the exact transcript; unpaired and escaped markers remain literal. Text stays selectable.
- Saved text-background opacity (0–100%, default 100%) changes only backing surfaces, not text opacity or artwork. The existing separate artwork preview and expansion behavior remain unchanged.
- Normal reader navigation presents a continuous conversation; reviewing an earlier checkpoint is now an advanced menu action. Existing timeline tools remain available. Chat list previews use a bounded excerpt of the last accepted reply on the active ancestry, including inherited replies after a fork; no discarded future or new model call.
- Regression tests cover preferences, presentation formatting, chat preview isolation and navigation. M8 build and device verification still required.
- M9 is a test/adaptation audit using existing stories without rewriting them. M10 remains final live model and Android verification/release.

## M9 — frozen-catalog roleplay regression suite

- Test all fourteen currently discoverable revision-two story definitions in Story mode. Also run thirty-turn Living World sessions for A Second Life, Unhurried, Summoned Together and The Only Human Beyond the Border.
- Use the actual orchestrator, context builder, versioned planner, SQLite ledger and a fresh offline reader after database reopen. The provider is deliberately scripted; the test prose is synthetic and is never added to any authored story.
- Acceptance checks: exact latest input, authored opening, token budget, mixed speech and private thought isolation, no involuntary scheduled/RPG consequences on ordinary chat, exact historical recall, internal chapter evidence, invalid reply rollback, directed correction under one visible chat, policy-allowed travel arrival/stay, persistent notes, and full transcript on reopening. Exercise older-message paging in longer sessions.
- Opening now carries the authored protagonist role as well as the premise and opening guide. M8 strict analysis failed on a deprecated import in its new text-formatting test; switched to the existing Material compatibility export.
- These checks are engine integration regressions, not proof of creative quality. Live-model scoring, native/device testing and release remain gated in M10. Do not rewrite the existing story definitions or change artwork to make tests pass.

## M10.1 — owner device feedback: reply length and speakers

- Replace the restrictive short-scene prompt with a flexible target of 180–300 words in 3–6 readable paragraphs. Direct response and agency remain higher priorities; do not stretch the plot to meet a word count or add model calls.
- Remove the manual listener dropdown from ordinary chat. Existing natural dialogue inference, character memory and advanced mechanical/social commands remain available.
- Derive highlighted dialogue names and compact speaker portraits from explicit known cast labels in actual narration (full names, unique first names, common bold variants). Do not select a portrait from a listener or mere character mention. Scene preview uses the last confirmed co-located speaker; historical/draft replies get an evidence-based speaker strip.
- No artwork files, story definitions or world state are changed by presentation. Preserve the exact selectable transcript and respect the existing artwork/focus setting.
- Tests cover label parsing, highlighted text, natural input without a dropdown and the new length prompt. Live AI/device confirmation remains required.

## M10.2 — restore legacy storytelling strengths

Owner device feedback: conversations improved but still lacked a coherent, self-propelling story. V4 restores the original Storyloom pattern: an active narrator, a rolling semantic story-so-far, authored thread context and bounded independent world activity. Preserve player agency, current story assets, all existing saved transcripts, and v1–v3 replay semantics.

- New reader turns select adaptive rules version 4. Old accepted turns are never recalculated. Retry uses its original intent. Explicit regeneration may use the new policy.
- Shorter narrator prompt emphasizes causal continuity, autonomous NPC interactions, meaningful opportunities, direct response and flexible story pacing. Active public arc hints remain available even between formal offers.
- V4 advances existing authored autonomous simulation while protecting the local conversational cast from abrupt scheduler relocation. Explicit narrative travel remains separately authorized.
- A periodic best-effort semantic summary uses the same provider/profile and quota-aware gateway every six revisions, references actual accepted episodes, and is carried into later prompts regardless of lexical relevance. No extra call on ordinary non-summary turns unless existing optional extraction is enabled. Summary failure cannot discard a valid narration, and a summary is never authoritative mechanical state or shared NPC knowledge.
- Existing artwork, catalog definitions, chat controls and database recovery remain intact. Actual live storytelling quality must be evaluated against the original Storyloom, not inferred from unit tests alone.

## M10.3 — distinguish author direction from player speech

Device report from Summoned Together: a marked third-person direction that Aurelia explains a threat and tells the class to check status was treated as if the protagonist proposed the idea aloud. The same dialogue changed a previously stated scholar-knight to an archivist. The active catalog defines a different default premise, so treating every scenario narrative rule as immutable also blocked user-led variation.

- Keep the original persisted action envelope and speech-only knowledge rules. Derive a narrator-facing meaning for each marked segment: player action, private thought, scene direction or ambiguous non-spoken prose.
- A user-directed NPC action/statement is to be depicted, not answered as a protagonist question. Allow deliberate local storyline variations, including fictional NPC claims, while retaining mechanical and safety constraints. Keep the exact previously established details unless corrected or deliberately changed.
- Carry the interpretation through recent history; preserve a longer latest accepted scene when the input budget allows. Rolling summaries explicitly retain directed developments and precise earlier facts.
- Regression coverage uses the owner's exact input and checks that its author direction is separated from speech and retained on reopen. Scripted tests establish data flow, not real model compliance. Do not describe this as a verified storytelling fix without live generation tests.

## Required next work

1. Narrative-first turn pipeline: reduce competing instructions; establish real scene context, answer the exact current input, then reconcile validated consequences. Free-form movement and other intent must affect the actual saved scene. Do not let scheduler preplanning override dialogue; keep deterministic mechanics only where actually appropriate. Version persisted semantics and test replay and backups.
2. Response validation: reject clearly invalid output or unsupported state transitions, provide regenerate/correction without contaminating accepted memory, and do not claim a deterministic validator can prove arbitrary prose coherence. Use a bounded structured outcome/evidence proposal or other validated mechanism; prefer a single affordable generation call where feasible. Do not automatically burn free quota through repeated retries.
3. Memory: preserve recent exchanges, canonical facts, current scene, NPC-specific knowledge/relationships, relevant lore, editable pinned facts and player notes. Chapters and summaries are internal compression, never mandatory save slots. Out-of-character correction is separate from speech.
4. Chat UX: one continuous chat per intentional new playthrough. Hide checkpoint mechanics from the normal reader; show previews, rename/delete, message regeneration/edit, and stable active chat selection. Keep optional alternate paths under an advanced control, not as multiple visible saves. Validate older-message paging and Android relaunch.
5. Artwork: show character images based on actual speaking character and backgrounds from validated current location; keep optional text opacity and reading-first design.
6. Adapt all 14 built-ins. Pilot A Second Life, Unhurried (conversation), Summoned Together (large cast), The Only Human Beyond the Border (exploration). No forced route, no protagonist takeover, no omniscient NPCs, no arbitrary plot escalation. Test ordinary responses, refusal, silence, private thoughts, mixed inputs, movement, corrections and 30+ turns.
7. Run full static analysis, unit/widget/native tests, backup migration checks, and live free-tier evaluation before a test APK. No main merge or release until verified.

## Known limitations

M4 adds narrowly validated movement reconciliation; general free-form changes still need validated narrative outcomes. Prompt rules and speech-channel isolation do not guarantee every model response is coherent. There is no new semantic output validator yet. The current chat index hides branches but legacy checkpoint navigation still exists, and rename/delete and previews are pending. No live provider test or device test has been performed for this branch at the time of writing.
