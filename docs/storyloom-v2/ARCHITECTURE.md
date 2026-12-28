# Storyloom 2.0 — architecture charter
Status: accepted product direction; implementation pending. Milestone 0.
Baseline: main at 157a7e899e88e97a0d7e00441cafb315eeecbd26 (v1.8.0+3).

## Product contract
- Three modes over one engine: Character (focused conversation), Story (scenario narrative), Living World (balanced autonomous simulation). Scenario controls freedom and optional RPG mechanics.
- Free-tier BYOK providers first; no compulsory account, server, paid embeddings or subscription. Local-first storage is not offline AI: relevant context goes to the chosen provider.
- Full directional NPC-to-NPC and NPC-to-player relationships. Slow-burn, personality-dependent romance; no automatic attraction or reward ladder. Characters can refuse, disagree, or pursue other goals.
- Independent knowledge, beliefs, secrets, witnesses and information propagation. No omniscient NPCs. Narrator knowledge and player-visible discoveries are separate.
- Time advances only on successfully committed player activity (including explicit continue/wait); never from wall-clock time, UI navigation, app closure or failed/cancelled generations.
- Immersive default UI; optional detailed stats and diagnostics, with spoiler controls.
- Multiple alternate timelines and non-destructive branching saves.
- Mature / 18+ content supported as an adult audience rating within provider policies: adult themes, age-appropriate relationships and consensual adult intimacy within permitted limits. Adult audience rating is not proof that individual characters are adults. Do not sexualize minors or age-ambiguous characters; no provider safeguard bypass, automatic refusal circumvention or unrestricted-generation promise. Preserve existing general/mature scenario labels and character ages; require explicit adult-rating opt-in and communicate provider restrictions. Content rating and provider outcome are separate fields.
- Fresh v2 adventures. Do not migrate v1 adventures or erase v1 data; a distinct database namespace (and side-by-side beta application ID, before installation) protects old data. Legacy app remains available. Preserve seed stories, existing artwork, branding, themes and character descriptions unchanged during architecture work.

## ADR-001 — dependency boundaries
Retain Dart, Flutter and SQLite (sqflite initially). Keep existing Provider UI state management until evidence warrants a change; no dependency churn at M0. All v2 logic lives under lib/v2 initially, legacy screens continue to use legacy engine until integration. Domain is pure Dart: immutable typed values, validated commands and events, deterministic reducers. Application orchestrates ports, never UI widgets or concrete database/network singletons. Infrastructure implements ports; UI invokes application use cases. Composition root injects adapters. See lib/v2/README.md. No code claims a module is implemented before tests exist.

## ADR-002 — authority and turn semantics
Canonical state is the authoritative persisted aggregate per timeline. LLM is creative narrator and proposal generator, never a direct database writer. Commands include stable request ID, timeline ID and expected head revision. Stage input, retrieve bounded context, propose local simulation developments, stream a draft narrative, validate typed proposals (identity, allowed operations, time, knowledge, rules, resource bounds), then atomically commit accepted narration, events, projections, memory and new head. Invalid proposal or incomplete stream cannot silently mutate world. A safe narrative-only fallback is allowed only when explicitly validated against unchanged state; otherwise retry/recover without commit. Never hold a SQLite write transaction during network calls. Serialize writes per timeline; stale-head/cancellation checks before commit. Cancellation aborts transport where supported, discards uncommitted draft; already incurred provider quota cannot be refunded. Idempotency key prevents duplicate turns on retries. Distinguish partial draft, accepted turn and failed request in UI. Never delete the old response before a replacement succeeds.

## ADR-003 — storage, timeline and replay
Versioned scenario schema with stable scenario/entity IDs; preserve legacy JSON content through adapter rather than modifying seeds. A world contains scenario revision, player, cast, locations, factions, relationships, knowledge, clock, arc state and optional RPG state. A timeline references parent timeline + fork revision; each head has immutable ordered events and materialized projections. Fork at committed checkpoint, using ancestry-aware read or independent snapshot, never share mutable branch rows. All branch-local state includes memory, private knowledge, relationships, RNG and scheduled events. Snapshots are acceleration/recovery, not substitutes for events; restore or replay must reproduce canonical state without fresh AI calls. Persist accepted AI outputs, event schema version and random outcomes; order by revision, not wall time. Transaction includes unique idempotency key and expected head update. Foreign keys and indexes on timeline/revision/identity; version migrations for v2 only. Backups exclude secrets and restore into a validated new namespace.

## ADR-004 — memory, character and world
Memory records: stable ID, kind (episodic/semantic/promise/relationship/summary), evidence event, owner/visibility, timestamp/revision, importance, status, supersession links. Retrieve via local indexed text/entity/event relevance + salience + recency under token budget; preserve canonical facts, unresolved obligations and contradictions, never globally inject secrets. Summaries are lossy aids, not source of truth. NPC profiles hold values, traits, motives, goals, constraints and speech; dynamic states hold mood, position and activity. Knowledge observations track subject, source, confidence and propagation; a belief may differ from fact. Relationship edges are directional and sparse; dimensions change from evidence-backed events, not arbitrary inactivity. Balanced scheduler processes due events and relevant NPCs deterministically with capped work per turn; no per-NPC AI calls. Consequences can occur off-screen but player learns them through observable channels. Narrative director suggests hooks, pacing and arcs, respects player agency and scenario constraints; no forced plot or romance. Optional RPG rules disabled unless scenario opts in.

## ADR-005 — provider and token contract
Gateway supports current Gemini/OpenRouter and existing compatible provider configurations; audit Groq, DeepSeek and custom OpenAI-compatible endpoints before migration. Keep provider IDs separate from model IDs; discover capabilities and model availability dynamically, retain manual IDs. Secret store scoped to provider profile; never put keys in prompts, logs, exports or source. Only explicit user-selected endpoints receive context; validate URL and transport security, disclose remote processing. Provider adapter returns typed delta/final/error/usage events with cancellation handle, request timeout, rate-limit and safety outcomes. Never retry a partial stream into the same buffer; retries use bounded backoff and idempotent local commits. No silent cross-provider fallback; never fallback to evade content restrictions. Prefer one call for simple conversation, one or two for complex turn; local validation/simulation, batch extraction, optional summarization and budgeted context. Targets are not yet measured. No hidden paid model calls. Models may fail formatting: capability-aware structured output or validated parser, with bounded recovery.

## Interfaces (design contracts, not implemented APIs)
| Port | Contract |
|---|---|
| ScenarioCatalog | list/get immutable revision; adapt legacy fixture; validate imports |
| TimelineRepository | create/fork/read head/load checkpoint/compare-and-commit atomic TurnCommit |
| EventRepository | ordered ancestry-aware replay; typed persisted events |
| SimulationEngine | pure plan/reduce(snapshot, command, seed), due work and validated events |
| CharacterEngine | goal/activity proposals constrained by knowledge and scenario |
| RelationshipEngine | apply evidence-backed directional changes |
| KnowledgeEngine | observe/share/retrieve actor-scoped knowledge |
| MemoryRepository/Retriever | query branch-scoped evidence within budget |
| ContextAssembler | build player-visible and actor-scoped context; redact irrelevant/private data |
| NarrativeDirector | choose optional hooks/pacing, validate narrative proposal against plan |
| AiGateway | stream(request, cancellation), capabilities, usage and typed failures |
| SecretStore | provider-profile read/write/delete, no export |
| TurnOrchestrator | submit/cancel/regenerate/fork with request ID + expected revision |

## Build order and gates
M0 branch, charter, audit, boundaries, baseline fixture checks and CI; no product behavior changes. M1 immutable models, fresh storage, atomic event commits and isolated forks; tests for rollback, replay and branch separation. M2 adapters, fake transport, cancellation and errors; no live key required for tests. M3 orchestrator with mock generation; prove retries, restart and safe regeneration. M4 memory/context; long-story retrieval and knowledge filtering. M5 actor goals/knowledge; no leakage. M6 relationships; event-evidenced NPC social graph. M7 scheduler; deterministic time, off-screen events, no background progression. M8 narrative director; player agency/pacing. M9 mode/RPG policies. M10 scenario adapter/creator/import/export; all legacy fixtures load. M11 functional UI (existing visual assets). M12 performance, quota, security, backups. M13 beta device testing. M14 signed release only after acceptance; do not merge main early.
M15 follows M14: recreate and redo all 16 built-in stories as a dedicated content milestone after the architecture release. This roadmap addition was confirmed on 2026-12-28. The existing story-preservation gate remains in place through M14; the planned story rebuild belongs to M15.

Each milestone requires actual tests and explicit evidence; failed/missing verification means partial or blocked, not done. No new stories, themes, art, voice, marketplace or cloud sync until architecture release.
