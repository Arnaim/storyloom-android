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

## Required next work

1. Narrative-first turn pipeline: reduce competing instructions; establish real scene context, answer the exact current input, then reconcile validated consequences. Free-form movement and other intent must affect the actual saved scene. Do not let scheduler preplanning override dialogue; keep deterministic mechanics only where actually appropriate. Version persisted semantics and test replay and backups.
2. Response validation: reject clearly invalid output or unsupported state transitions, provide regenerate/correction without contaminating accepted memory, and do not claim a deterministic validator can prove arbitrary prose coherence. Use a bounded structured outcome/evidence proposal or other validated mechanism; prefer a single affordable generation call where feasible. Do not automatically burn free quota through repeated retries.
3. Memory: preserve recent exchanges, canonical facts, current scene, NPC-specific knowledge/relationships, relevant lore, editable pinned facts and player notes. Chapters and summaries are internal compression, never mandatory save slots. Out-of-character correction is separate from speech.
4. Chat UX: one continuous chat per intentional new playthrough. Hide checkpoint mechanics from the normal reader; show previews, rename/delete, message regeneration/edit, and stable active chat selection. Keep optional alternate paths under an advanced control, not as multiple visible saves. Validate older-message paging and Android relaunch.
5. Artwork: show character images based on actual speaking character and backgrounds from validated current location; keep optional text opacity and reading-first design.
6. Adapt all 14 built-ins. Pilot A Second Life, Unhurried (conversation), Summoned Together (large cast), The Only Human Beyond the Border (exploration). No forced route, no protagonist takeover, no omniscient NPCs, no arbitrary plot escalation. Test ordinary responses, refusal, silence, private thoughts, mixed inputs, movement, corrections and 30+ turns.
7. Run full static analysis, unit/widget/native tests, backup migration checks, and live free-tier evaluation before a test APK. No main merge or release until verified.

## Known limitations

The first slice still uses the v2 deterministic pre-narration world planner; arbitrary narrative movement is not yet reconciled into world state. Prompt rules and speech-channel isolation do not guarantee every model response is coherent. There is no new semantic output validator yet. The current chat index hides branches but legacy checkpoint navigation still exists, and rename/delete and previews are pending. No live provider test or device test has been performed for this branch at the time of writing.
