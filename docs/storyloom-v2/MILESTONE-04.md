# Milestone 4 — Advanced memory and bounded context

Status: implemented on the isolated storyloom-v2 branch; the automated verification result for the final commit must be observed. No release or production UI integration.

## Data and provenance

- Extended MemoryRecord with owner, evidence ID, originating turn revision, origin, active/archive/resolved/superseded status, pin, entity references, optional normalized subject/value and correction/source references. Existing M1–M3 memory JSON omits default metadata exactly as before, retaining canonical replay compatibility.
- New memory events are transactional with accepted turns. The repository validates their evidence revision for newly created records. Summary and correction references are checked for same owner, kind/scope and valid lineage; the event ledger retains originals.
- Explicit trusted-local curation API supports semantic, relationship and promise claims, pins, correction, archival and promise resolution. Pinned memories cannot be archived; an explicit correction preserves the pin and supersedes rather than deletes the original. Conflicting active claims coexist and are marked uncertain, not promoted to canonical world facts. User-facing edit/resolve/pin controls are deferred to the functional UI milestone; the current curation API produces validated events for trusted application callers, not arbitrary model-provided patches.

## Local memory engine

- Every accepted turn captures a bounded exact action/narration excerpt, linked named entities and source turn ID. Full accepted text remains in the ledger. Ordinary memory capture adds zero AI requests.
- Explicit player dialogue beginning with "I promise" or "I vow" creates a high-salience unresolved promise record, deduplicating matching active excerpts. No guessing NPC promises, emotions or hidden intentions from free prose. Explicit resolution is available via the lifecycle event; automatic semantic fulfillment detection is not implemented.
- The existing optional second AI call can extract literal evidence-backed observations; validated player observations are mirrored into memory as scoped evidence, with normalized exact-text deduplication. Observations are not canonical facts.
- Every 12 committed revisions, a bounded extractive consolidation picks up to four recent high-salience episodes and references their exact records. Originals remain retained. Summaries are excluded from retrieval if a source becomes inactive; no AI-generated summary, automatic deletion or irreversible consolidation.

## Retrieval and context

- MemoryIndex builds local inverted Unicode word/entity postings from the exact selected checkpoint and one actor's active records. CJK bigrams, rare-term relevance, entity affinity, importance, bounded recency and unresolved-promise priority. No paid embeddings, extra model calls, global shared index or cross-timeline cache. Ranking is deterministic. This is lexical retrieval, not semantic/vector search.
- Conflicts are detected only for explicit normalized subject/value claims within one owner. Natural-language contradiction detection and semantic entailment are not claimed.
- Narration context contains only player-scoped memory and observations. Pinned player memories are mandatory; insufficient budget is reported instead of silently dropping them. The current action/rules remain intact, most recent transcript is prioritized, optional ranked long-term memory uses at most 45% of the remaining estimated budget after mandatory material and latest scene. Up to 12 optional memory entries, with summary/source duplicate suppression. Candidate conflicts are labeled; not treated as facts. Full actor-specific knowledge and disclosure rules arrive in M5.
- The normal turn path reads the current canonical materialized head under journal ownership and fetches at most eight transcript turns via an ancestry-aware bounded SQL query. Historical forks/recovery still replay and verify the exact selected revision. The in-memory index is rebuilt from the checkpoint; persistent FTS/vector indexes and performance profiling may be considered later.

## Verification

Previous M3 CI run 52229017405: repository-wide analysis passed; strict v2 analysis stopped on two unnecessary-this informational lints. These were corrected in M4 without weakening the CI gate. The previous run did not execute tests or build.

New tests: test/v2/memory_engine_test.dart (8) and three added real-SQLite integration cases in test/v2/turn_orchestrator_test.dart. Coverage includes old wire compatibility, promise recall after 260 intervening turns, deterministic extraction/consolidation, explicit resolution, competing claims and correction, pinned budget behavior, multilingual lexical terms, actor visibility, exact observation deduplication, commit/restart/idempotency, branch isolation, bounded inherited history and rejected draft memory.

Run:
    flutter analyze --fatal-infos lib/v2
    flutter analyze --fatal-infos test/v2
    flutter test test/v2
    flutter test
    flutter build apk --debug

## Limits and next work

- Recall and evidence preservation are implemented but real narrative memory quality is not proven until live-model/device tests. Semantic paraphrase, entity aliases, natural-language fact extraction, automatic promise fulfillment, actor-specific experience capture and robust knowledge propagation remain later work. Narration excerpts are what the reader saw, not proof the player avatar or an NPC learned every detail. M5 must enforce actual actor knowledge.
- Canonical facts are not automatically injected into the player's prompt because current fact records lack visibility metadata. The curated pinned claim mechanism preserves known facts/claims without exposing arbitrary world secrets.
- The current projection stores all memories in JSON and builds an in-memory index per request. This is bounded in prompt size, not in retained storage or index-build cost. Long-term storage/compaction and retrieval benchmarking are future optimization work. No destructive pruning.
- No new dependencies, content changes, artwork changes, themes, APK release or main merge. Main/device testing deferred as requested. A pending or cancelled CI run is not a passing result.
