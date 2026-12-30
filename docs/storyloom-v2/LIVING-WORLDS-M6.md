# M6 — verification and artwork regression fixes

Initial full CI at 3263f7b: 519 passed, 28 failed. Every reported failure was the catalog release smoke test's stale hard-coded scenario revision 2 expectation (the active editions are now 3). Preserve all state, replay, backup, idempotency and provider budget assertions; compare pinned scenario revision with the input definition.

Artwork: all 191 source and runtime artwork Git blobs match. Do not replace or regenerate the supplied art. Add support for explicit, unique short names and authored nicknames in speaker lines; no extra AI request, no guessing for ambiguous names or unlabelled prose. Add a production-reader widget test with real Unhurried portraits and backdrop and background toggle; verify text remains opaque and settings do not generate a turn or change world state.

Add a release APK byte-level asset gate for all 191 WebP files. Existing source verification is retained. Missing artwork for unillustrated actors and locations remains a graceful fallback. No fictional audio features. Live provider behavior and physical Android checks remain unverified until actually tested.
