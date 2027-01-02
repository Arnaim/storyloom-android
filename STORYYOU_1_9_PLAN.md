# StoryYou 1.9 — approved scope and release gates

Base: 1919197a330be4557dbfc19c0734e0b56b9ec644, owner-tested StoryYou 1.8.2.
Keep the approved original engine, exact Arcanum opening/profiles/artwork,
branding, phone reader, story roster, and existing saves. No new story intake yet.

## Relationship foundation
- Everyone gets a five-stage trust meter, derived from legacy trust score.
- Eligible adult female NPCs also get five romance stages, beginning at zero.
  Trust alone never creates romance; feelings grow or regress independently.
- The pure RelationshipProgress model preserves old trust and stores a
  separate bounded romance score in existing NPC details. The first commit
  introduces the model and tests only; it does not yet alter gameplay.
- Set explicit eligibility from scenario-specific, authored character
  metadata. Arcanum's eight female and three male profiles are known; do not
  infer eligibility merely from names. Audit legacy cast metadata before
  enabling romance for those characters. New stories declare it on intake.
- Use existing AI analysis request with a bounded romance delta and
  evidence-based instructions. No additional request just for meters.
  Apply at most one update per character per accepted narrative. Ordinary
  friendliness, inactivity and politeness are not automatic romantic progress.
  Keep the meter in the story menu/character tab, not in the reader.

## History consistency
The original engine already has editing, regenerate, and rewind, but:
- An AI edit updates content without updating active variants; the prompt
  uses activeContent and can therefore ignore the correction.
- An edit may leave later messages, NPC memories and world state stale.
- Regeneration deletes the old narrative but does not restore prior world
  state, risking duplicate trust, items and facts.
- Pure rewind currently generates a new narration even when no action was
  supplied. Delete-from-here also intentionally leaves the current world.
- Older saves may not have a suitable checkpoint; never silently destroy
  a timeline that cannot be restored.
- Restore the pre-turn checkpoint, discard invalid later transcript and
  derived memories, persist the accepted correction (preserving speech/action
  semantics and replacing stale variants), and re-analyze edited AI text.
  A confirmed rewind should not generate a new turn or consume an API call.
  Ensure failed AI requests do not irreversibly destroy the old branch.
- Include regression tests for edits, retry, regeneration, save reload,
  exact rollback, and no double application of relationship updates.

## Release
No changes to the tested 1.8.2 branch or APK. Do not publish this branch until
history integration, relationship UI and save tests are complete. Add a
separate CI guard for the intentionally changed files, while retaining exact
artwork/content verification and existing signing/application ID checks.
Build and verify the actual 1.9 APK only after all tests pass; owner phone
testing remains required.
