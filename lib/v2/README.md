# Storyloom v2 module root

The default application on `storyloom-v2` now uses this engine and its functional
M11 presentation layer. M1–M10 supply immutable state, isolated timelines,
transactional generation, local memory, characters and relationships, the bounded
world scheduler, narrative direction, experience/RPG policies, creator drafts and
portable scenario transfer. M11 connects those services to the library, scenario
entry, reader, settings, creator and import/export screens.
M12 adds bounded checkpoint paging, persistent conservative usage accounting,
optional daily caps, defensive protocol limits and complete adventure backups.
M13 adds native Android acceptance targets, beta APK delivery, and fixes for
document-provider extension filtering and secure-store error preservation.

| Directory | Responsibility |
| --- | --- |
| `domain/` | Pure Dart immutable entities, commands, events, policies, reducers and scenario formats |
| `application/` | Ports, turn orchestration, context, local engine coordination and authoring use cases |
| `infrastructure/` | SQLite, legacy scenario adapter, secure storage, preferences and provider transports |
| `presentation/` | Session, library, scenario entry, reader/controller, scoped views, settings, editor and transfer UI |
| `composition/` | Adapter injection, runtime ownership and presentation bootstrap |
| `test/v2/` at repository root | Domain, port, repository, controller, widget and integration tests |

Domain depends only on Dart. Application imports domain and defines ports.
Infrastructure and presentation consume those contracts; composition chooses
concrete implementations. Domain/application code does not import Flutter UI,
the legacy singleton database, provider SDKs or concrete network clients.

`StoryloomApp` owns one `StoryloomSession`. Bootstrap creates one
`StoryloomRuntime`, installs the frozen catalog, recovers interrupted requests,
and loads settings and library data. The session exposes catalog, drafts,
creator, transfers, timelines, journal, engine, gateway, usage and backup ports
to screens. One budgeted gateway wraps the selected provider adapter for both
story generation and explicit Settings discovery/connection tests.
Screen refreshes and navigation never start a turn. Streamed text stays
provisional until commit, and an eligible exact retry preserves the journaled
intent. A checkpoint fork is local; regeneration creates a separate branch and
preserves the accepted source timeline.

Ordinary previews and reader panels use public metadata or player-scoped views.
Complete scenario/state inspection requires the spoiler diagnostic action.
Creator documents and exported scenario packages intentionally contain authored
secrets; they do not contain adventure history, provider settings or credentials.
Keys are held separately in provider/endpoint-bound secure storage.

Adventure backups use a separate versioned format: one immutable scenario
revision, attached assets, base/head snapshots and accepted local events for all
branches. Validation checks bounded structure, ancestry, evidence and exact replay
without executing current planners. Restore writes a new adventure namespace in
one transaction, preserves historical evidence IDs, and rejects conflicting
scenario/assets without overwriting them. Keys, usage, preferences, requests and
drafts are excluded. Production decoding and export preparation run off the UI
isolate; SQLite transactions retain ownership of consistent reads and atomic writes.

Usage reservations are serialized and persisted before provider I/O. Optional
daily caps use UTC days; failed and interrupted attempts are never refunded as an
assumed billing adjustment. Reported provider counts remain separate from
estimates. Unreadable usage storage blocks new AI work until a safe restart/read
or explicit confirmed repair; browsing and saved reading remain available.

The v2 database is `storyloom_v2.db`; its Android ID is
`io.storyloom.storyloom.v2`. The default v2 entry point does not open the v1
database or migrate v1 adventures. The original source root remains available
through `lib/main_legacy.dart` and `lib/legacy_app.dart`. Existing sixteen-story
source, themes, artwork, branding and fonts remain preserved.

See the [architecture charter](../../docs/storyloom-v2/ARCHITECTURE.md),
[baseline audit](../../docs/storyloom-v2/BASELINE-AUDIT.md),
[M10 authoring/transfer contract](../../docs/storyloom-v2/MILESTONE-10.md), and
[M11 UI contract](../../docs/storyloom-v2/MILESTONE-11.md), and
[M12 performance, quota, security and backup contract](../../docs/storyloom-v2/MILESTONE-12.md). Historical reports
record their own milestone; M11 supersedes their earlier presentation-pending
notes. Verification remains tied to actual local and commit-specific CI results.
M13's [native acceptance contract](../../docs/storyloom-v2/MILESTONE-13.md) separates
real emulator/plugin results from physical-phone and live-provider testing.
Main merge and signed release remain held for M14 after acceptance. M15 follows that release
and recreates all 16 built-in stories. Preserve the existing story content
through M14; the deliberate content rebuild is scheduled for M15.
