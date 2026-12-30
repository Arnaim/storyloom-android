# Living Worlds — M3 input semantics

- Say: all text is an utterance. A directed, reachable listener receives only the spoken content.
- Do: all text is an action description, never a quoted utterance. NPC perception of visible actions is guided by the narrator; the model must not treat unwitnessed actions or hidden intentions as knowledge.
- Think: explicitly private chat input. It is sent to the selected AI provider for acknowledgment, but never advances the world clock, creates world events, triggers observation extraction, or becomes later in-world context. It remains in the saved conversation.
- OOC: explicitly outside the scene, also without state changes. Up to three recent OOC instructions from the last eight ledger turns are supplied separately to the model as presentation preferences, not NPC beliefs. This is not a permanent global instruction setting.
- Mixed: opt-in, explicit *actions* and "speech" (straight or curly double quotes). Unmarked or malformed spans are rejected; both kinds are required. Only the quoted text can be written as a directed listener's speech evidence. Free-form or ambiguous listening never invents durable NPC knowledge.

Private turns are recorded in the timeline for retry, review and history, but have an empty event list enforced by the deterministic planner and the SQLite commit validator. The AI reply is marked outside the scene. Existing action envelopes are unchanged; newly created private or mixed actions require a reader that understands those new action kinds.

The prompt cannot guarantee that a live language model never misinterprets an observable action. Test with live Gemini before release. These changes do not implement dynamic art or background overlays (M4).
