# StoryYou Living Worlds — M1 audit and M2 starter

Base: 8ec16b2c38b3502f11903759d28c71c02adfb7c8 (2.0.0-beta.15+15). Source review, not a device reproduction.

## Findings
- reader_page.dart displays accepted narration as one SelectableText and scene artwork above it. _sceneSpeaker derives from the selected listener or the player's prior target, not the NPC actually speaking.
- reader_scene_artwork.dart resolves a bundle manifest and uses an exact scenario/location/actor lookup. The preview is capped at 164 logical pixels and hidden in focus mode or when showSceneArt is false. Missing assets or unmatched IDs shrink the widget.
- All 14 registered packs have their mapped portrait and background filenames in the source tree, and pubspec declares their directories. This does not verify the installed APK manifest, active location mapping at runtime, or actual device visibility.
- PlayerAction.say and PlayerAction.act have separate serialized kinds. ReaderController.submitText preserves the distinction; CharacterEngine.dialogueTarget rejects non-say actions. The common narrator sees action text and previously had only generic action-type guidance. Do not equate action text with witnessed speech.
- turn_context.dart requests interactive-fiction prose, provides long scene guides and authored tone, and returns unstructured text; the reader has no reliable speaker metadata. Merely restyling the existing text cannot fix speaker attribution.
- Free-form movement currently does not mutate the authoritative location; travel commands do. Natural travel needs validated location transitions rather than guessing from prose.

## Implementation sequence
1. M2 starter: dialogue-first prompt and explicit perception boundaries, without altering serialized turns or immutable scenarios. Keep natural short exchanges; expand only as warranted. Add regression assertions and retain the catalog budget audit.
2. M2 full: flexible response length (Conversational, Balanced, Immersive), chronological chat with player inputs and NPC exchanges; preserve history, streaming, cancellation, retry, fork and legacy prose rendering.
3. M3: explicit Say / Do / Think / OOC and mixed-input semantics; preserve player agency and actor-specific knowledge. Validate speech attribution, avoid mind reading, preserve compatibility and do not treat OOC as an in-world action.
4. M4: validated speaker IDs and observable scene/location state, compact per-speaker portraits, optional stationary full chat background, semi-transparent bubble surfaces only (opaque text), independent portrait visibility and persisted preferences. Missing art falls back; never use arbitrary model paths. Test light and dark modes and contrast; keep current branding.
5. M5: pilot Unhurried and Summoned Together, then adapt all 14 story openings and runtime guidance without losing lore. Preserve canonical content and existing save data unless migration is explicitly agreed.
6. M6/M7: widget and engine tests, provider smoke tests including Gemini Flash Lite, Android device checks, release build and stable release only after acceptance.

## Acceptance cases
- NPC speaks without explicit listener; correct portrait is shown. Multiple speakers get their own identity. Unknown or absent NPCs never show an unrelated portrait.
- Say is audible; Do is only observable; Think is private; OOC is not a fictional utterance. Mixed dialogue and actions stay distinct.
- A location changes only when an authoritative transition is accepted. Background remains stationary as chat scrolls; toggle does not hide portraits or reduce font opacity. Missing location art retains a legible plain background.
- Casual exchanges are short, character-driven and do not auto-advance the plot; combat/exploration can expand naturally. Player actions are not repeated as narration or invented.
- Existing checkpoint navigation, cancellation, regenerate, save/reload, memory, RPG and provider limits remain intact.

No live provider or physical Android verification performed in M1. Do not label this starter a completed roleplay or artwork overhaul.
