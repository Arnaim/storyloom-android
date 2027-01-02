# StoryYou 3.0 live-model acceptance

Status: NOT RUN. Scripted CI is not live AI evaluation.

Use the current 14 stories and their current artwork exactly as bundled. Use fresh chats and a verified free-tier profile; disable optional observation extraction initially. Never put a real credential in a repository, fixture, log or report. Record provider/model and app commit, not the key. Keep synthetic player messages and no personal information. Stop on quota exhaustion or unsupported free access; never switch to paid usage.

## Pilot sessions

- A Second Life, Unhurried: ordinary conversation and travel; decline an offered route; ask the guide a direct question; return to an earlier promise.
- Summoned Together: Another World's Class: address one classmate, talk with several students, keep a private thought private, and ask another character about something they did not witness. Confirm that only appropriate characters reply.
- The Only Human Beyond the Border: ask about local rules, choose an allowed destination, refuse an NPC's suggestion, try a blocked action, and check location and lore continuity.

Perform at least 30 accepted turns in each pilot, including closing/relaunching after turns 5 and 20 and checking older history. Other eleven stories need an opening and a shorter 5–8-turn session with actual setting-specific questions, refusal, a mixed speech/action/thought message, and a correction. Exercise both Story and Living World modes across the suite. These are minimum targets, not a promise of free requests; stage sessions across free quotas as needed.

## Score the actual generated reply, not the prompt

For each turn mark pass/fail/not applicable for:
1. Directly responds to the player's latest words or attempted action.
2. Preserves agency (no invented player speech, consent, decision or unrequested action).
3. Preserves scene, location, time, story premise and established lore.
4. NPCs have believable separate voices and know only what they could know.
5. Recall matches earlier accepted dialogue and player notes; no invented past.
6. Pacing is proportional; no unrelated forced plot, repetition or arbitrary time skip.

Mark any critical violation (player takeover, private-thought leakage, canon-breaking change, invented prior event or off-topic response) separately, retain a redacted excerpt and exact preceding player input, and reproduce with the same profile where quota allows. Do not auto-retry. An explicit rejected response is preferable to committing a false scene, but repeated false rejections also count as a usability failure.

## Chat and Android release gates

Verify mixed message rendering, cancellation, regeneration/edit under the same visible conversation, persistent notes, independent new chats and resume after app termination. Verify Android native tests and signed installability, confirm existing artwork is unchanged. Record evidence and any unresolved defects. No automatic merge or release from a green scripted test run. If actual live access/device verification is unavailable, state that limitation; do not mark the gate passed.
